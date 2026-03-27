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

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader?.startsWith("Bearer ")) {
      return new Response("Unauthorized", { status: 401 });
    }

    const jwt = authHeader.replace("Bearer ", "");
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const supabaseAdmin = createClient(supabaseUrl, serviceKey);

    const { data: userData, error: authErr } = await supabaseAdmin.auth.getUser(
      jwt,
    );
    if (authErr || !userData.user) {
      return new Response("Unauthorized", { status: 401 });
    }
    const user = userData.user;

    const body = await req.json() as { message_id?: string };
    const messageId = body.message_id?.trim();
    if (!messageId) {
      return new Response(JSON.stringify({ error: "message_id required" }), {
        status: 400,
        headers: { "Content-Type": "application/json" },
      });
    }

    const { data: msg, error: msgErr } = await supabaseAdmin
      .from("messages")
      .select("id, chat_id, sender_user_id, sender_id, message")
      .eq("id", messageId)
      .maybeSingle();

    if (msgErr || !msg) {
      return new Response("Not found", { status: 404 });
    }

    const senderId = String(
      (msg as Record<string, unknown>).sender_user_id ??
        (msg as Record<string, unknown>).sender_id ??
        "",
    );
    if (senderId !== user.id) {
      return new Response("Forbidden", { status: 403 });
    }

    const { data: parts } = await supabaseAdmin
      .from("chat_participants")
      .select("user_id")
      .eq("chat_id", (msg as Record<string, unknown>).chat_id as string);

    const recipientIds = (parts ?? [])
      .map((p: { user_id: string }) => p.user_id)
      .filter((id: string) => id && id !== user.id);

    if (recipientIds.length === 0) {
      return new Response(JSON.stringify({ ok: true, sent: 0 }), {
        headers: { "Content-Type": "application/json" },
      });
    }

    const { data: userRows } = await supabaseAdmin
      .from("users")
      .select("tokens")
      .in("id", recipientIds);

    const tokens: string[] = [];
    for (const row of userRows ?? []) {
      const t = (row as { tokens?: unknown }).tokens;
      if (Array.isArray(t)) {
        for (const x of t) {
          if (typeof x === "string" && x.length > 0) tokens.push(x);
        }
      }
    }

    if (tokens.length === 0) {
      return new Response(JSON.stringify({ ok: true, sent: 0 }), {
        headers: { "Content-Type": "application/json" },
      });
    }

    const app = getFirebaseApp();
    const messaging = getMessaging(app);

    const title = "رسالة جديدة";
    const text = String((msg as Record<string, unknown>).message ?? "");
    const snippet = text.length > 200 ? text.slice(0, 200) + "…" : text;

    let sent = 0;
    for (const token of tokens) {
      try {
        await messaging.send({
          token,
          notification: { title, body: snippet || " " },
          data: {
            type: "chat_message",
            chat_id: String((msg as Record<string, unknown>).chat_id),
            message_id: String((msg as Record<string, unknown>).id ?? ""),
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
