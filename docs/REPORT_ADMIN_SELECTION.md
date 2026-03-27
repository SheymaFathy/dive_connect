# تقرير تعديلات اختيار الأدمن (Support Ticket System)

**التاريخ:** 2025  
**الغرض:** توثيق التعديلات لإرسالها لفريق تطبيق الأدمن للمزامنة

---

## 1. المشكلة السابقة

- كان يتم اختيار **أدمن واحد فقط** عند إنشاء تذكرة دعم جديدة
- استخدام `.limit(1).single()` من Supabase:
  - يختار أول أدمن عشوائياً (حسب ترتيب قاعدة البيانات)
  - **يفشل** إذا كان هناك أكثر من أدمن واحد (لأن `.single()` يتوقع صفاً واحداً فقط)
- النتيجة: بعض الأدمنز لا يصلهم التذكرة، أو فشل إنشاء التذكرة تماماً

---

## 2. الحل المطبق (تطبيق المستخدم)

### 2.1 الدالة: `getOrCreateSupportChat`

**الملف:** `lib/features/chat/data/repositories/chat_repository.dart`

**الكود القديم:**
```dart
final admin = await _supabase
    .from('users')
    .select('id')
    .eq('role', 'admin')
    .limit(1)
    .single();

await _supabase.from('chat_participants').insert({
  'chat_id': newChatId,
  'user_id': admin['id'],
  'role': 'admin',
});
```

**الكود الجديد:**
```dart
final admins = await _supabase
    .from('users')
    .select('id')
    .eq('role', 'admin');

if (admins != null && (admins as List).isNotEmpty) {
  final adminRows = (admins as List)
      .map((a) => {
            'chat_id': newChatId,
            'user_id': a['id'],
            'role': 'admin',
          })
      .toList();
  await _supabase.from('chat_participants').insert(adminRows);
}
```

### 2.2 الفرق الرئيسي

| البند | القديم | الجديد |
|-------|--------|--------|
| عدد الأدمنز | 1 فقط | كل الأدمنز |
| طريقة الجلب | `.limit(1).single()` | `.select().eq('role','admin')` |
| الإدراج | صف واحد | صف لكل أدمن |
| الفشل مع أكثر من أدمن | نعم | لا |

---

## 3. المطلوب في تطبيق الأدمن

### 3.1 قاعدة البيانات

- جدول `chat_participants` يدعم **أكثر من أدمن** لنفس `chat_id`
- كل أدمن له `role = 'admin'` يُضاف كـ participant عند إنشاء التذكرة

### 3.2 منطق عرض التذاكر

- قائمة التذاكر تعتمد على `chat_participants` وليس `chats`
- أي أدمن يرى التذاكر التي هو `participant` فيها:
  ```sql
  SELECT chat_id FROM chat_participants 
  WHERE user_id = :current_admin_id
  ```

### 3.3 عند إنشاء تذكرة من طرف المستخدم

- لا يلزم أي تعديل في تطبيق الأدمن إذا كان يعتمد على `chat_participants`
- التذكرة ستظهر لكل الأدمنز الموجودين في `chat_participants` لهذه التذكرة

---

## 4. ملخص للمطور

1. **إزالة** أي استخدام لـ `.limit(1).single()` عند جلب الأدمن
2. **إضافة** كل المستخدمين بـ `role = 'admin'` إلى `chat_participants` عند إنشاء تذكرة جديدة
3. **التأكد** من أن قائمة التذاكر تُبنى من `chat_participants` للمستخدم الحالي
