import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";
import { initializeApp, cert, getApps } from "npm:firebase-admin/app";
import { getMessaging } from "npm:firebase-admin/messaging";

function getFirebaseApp() {
  if (getApps().length) return getApps()[0]!;
  const raw = Deno.env.get("FIREBASE_SERVICE_ACCOUNT_JSON");
  if (!raw) throw new Error("Missing FIREBASE_SERVICE_ACCOUNT_JSON secret");
  return initializeApp({ credential: cert(JSON.parse(raw)) });
}

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") {
    return new Response("Method Not Allowed", { status: 405 });
  }

  const secret = req.headers.get("x-webhook-secret");
  if (!secret || secret !== Deno.env.get("WEBHOOK_SECRET")) {
    return new Response("Unauthorized", { status: 401 });
  }

  try {
    const payload = await req.json() as {
      type?: string;
      record?: Record<string, unknown>;
      old_record?: Record<string, unknown>;
    };

    const record = payload.record;
    if (!record) {
      return new Response(JSON.stringify({ ok: false, error: "no record" }), {
        status: 400,
        headers: { "Content-Type": "application/json" },
      });
    }

    const role = String(record.role ?? "");
    const status = String(record.status ?? "");
    const oldStatus = String(payload.old_record?.status ?? "");

    if (role !== "diver" || status !== "approved" || oldStatus === "approved") {
      return new Response(JSON.stringify({ ok: true, skip: true }), {
        headers: { "Content-Type": "application/json" },
      });
    }

    const userId = String(record.id ?? "");
    if (!userId) {
      return new Response(JSON.stringify({ ok: false, error: "no user id" }), {
        status: 400,
        headers: { "Content-Type": "application/json" },
      });
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const supabaseAdmin = createClient(supabaseUrl, serviceKey);

    const { data: row } = await supabaseAdmin
      .from("users")
      .select("tokens")
      .eq("id", userId)
      .maybeSingle();

    const tokens: string[] = [];
    const t = (row as { tokens?: unknown } | null)?.tokens;
    if (Array.isArray(t)) {
      for (const x of t) {
        if (typeof x === "string" && x.length > 0) tokens.push(x);
      }
    }

    if (tokens.length === 0) {
      return new Response(JSON.stringify({ ok: true, sent: 0 }), {
        headers: { "Content-Type": "application/json" },
      });
    }

    const app = getFirebaseApp();
    const messaging = getMessaging(app);

    const title = "تم قبول حسابك";
    const body = "يمكنك الآن استخدام التطبيق بكامل الميزات.";

    let sent = 0;
    for (const token of tokens) {
      try {
        await messaging.send({
          token,
          notification: { title, body },
          data: {
            type: "diver_approved",
            click_action: "FLUTTER_NOTIFICATION_CLICK",
          },
          android: {
            notification: {
              channelId: "high_importance_channel",
            },
          },
        });
        sent++;
      } catch (e) {
        console.error("FCM send error:", e);
      }
    }

    return new Response(JSON.stringify({ ok: true, sent }), {
      headers: { "Content-Type": "application/json" },
    });
  } catch (e) {
    console.error(e);
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }
});
