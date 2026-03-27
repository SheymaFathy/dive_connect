# تقرير توحيد شكل فقاعات الرسائل

**الغرض:** توثيق تصميم الفقاعات الحالي لاستخدامه في تطبيق الأدمن أو أي شاشة شات أخرى

---

## 1. المواصفات الحالية

### 1.1 هيكل كل رسالة

```
┌─────────────────────────────────────┐
│  اسم المرسل (داخل الفقاعة)         │  ← خط صغير 11px، لون أبيض 90%
│                                     │
│  نص الرسالة                         │  ← AppTextStyles.title18White
└─────────────────────────────────────┘
         وقت الإرسال (خارج الفقاعة)    ← 11px، لون أبيض 54%
```

### 1.2 الألوان

| نوع الرسالة | لون الخلفية |
|-------------|-------------|
| رسالة المستخدم الحالي (أنت) | `AppColors.primaryColor` |
| رسالة الطرف الآخر | `Colors.black38` |

### 1.3 الأبعاد والهوامش

| العنصر | القيمة |
|--------|--------|
| أقصى عرض للفقاعة | 75% من عرض الشاشة |
| padding داخلي | horizontal: 14, vertical: 10 |
| المسافة بين الفقاعات | 4 (vertical) |
| المسافة بين الفقاعة والوقت | 2 |

### 1.4 الحواف (Border Radius)

**رسالة المستخدم (يمين):**
- `topLeft: 18`
- `topRight: 18`
- `bottomLeft: 18`
- `bottomRight: 4`

**رسالة الطرف الآخر (يسار):**
- `topLeft: 18`
- `topRight: 18`
- `bottomLeft: 4`
- `bottomRight: 18`

### 1.5 تنسيق النصوص

**اسم المرسل:**
```dart
AppTextStyles.title12White500.copyWith(
  color: Colors.white.withOpacity(0.9),
  fontSize: 11,
)
```

**نص الرسالة:**
```dart
AppTextStyles.title18White
```

**وقت الإرسال:**
```dart
AppTextStyles.title12White500.copyWith(
  color: Colors.white54,
  fontSize: 11,
)
```

### 1.6 تنسيق الوقت

- **نفس اليوم:** `HH:mm` (مثل 17:35)
- **يوم مختلف:** `dd/MM HH:mm` (مثل 25/02 17:35)

---

## 2. كود الـ Widget (للنسخ)

```dart
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    required this.isMe,
    required this.senderName,
    required this.message,
  });

  final bool isMe;
  final String senderName;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.75,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMe ? AppColors.primaryColor : Colors.black38,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(isMe ? 18 : 4),
          bottomRight: Radius.circular(isMe ? 4 : 18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            senderName,
            style: AppTextStyles.title12White500.copyWith(
              color: Colors.white.withOpacity(0.9),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: AppTextStyles.title18White,
          ),
        ],
      ),
    );
  }
}
```

---

## 3. ترتيب العناصر في القائمة

- **اسم المرسل:** داخل الفقاعة، فوق نص الرسالة
- **نص الرسالة:** داخل الفقاعة
- **وقت الإرسال:** خارج الفقاعة، أسفلها، بمحاذاة الفقاعة (يمين للمستخدم، يسار للطرف الآخر)

---

## 4. المحاذاة

- رسائل المستخدم: `CrossAxisAlignment.end` (يمين)
- رسائل الطرف الآخر: `CrossAxisAlignment.start` (يسار)
