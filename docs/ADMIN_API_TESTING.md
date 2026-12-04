# اختبار إدارة طلبات الانضمام

> نفّذ هذه الخطوات محليًا فقط. لا تستخدم بيانات هوية حقيقية في الاختبار.

## 1) ترقية حسابك إلى Admin مرة واحدة

أنشئ حسابًا عاديًا من endpoint التسجيل، ثم نفّذ SQL داخل قاعدة بيانات التطوير:

```sql
UPDATE "User"
SET role = 'ADMIN'
WHERE phone = 'ضع_رقم_حسابك_هنا';
```

سجّل خروجًا ثم دخولًا مرة أخرى حتى يصدر JWT جديد يحمل role=ADMIN.

## 2) عرض الطلبات

```http
GET /api/admin/applications
Authorization: Bearer ADMIN_ACCESS_TOKEN
```

يمكن تمرير حالة اختيارية: `?status=PENDING`.

## 3) قبول أو رفض طلب

```http
PATCH /api/admin/applications/APPLICATION_ID/review
Authorization: Bearer ADMIN_ACCESS_TOKEN
Content-Type: application/json

{ "status": "APPROVED", "reviewNote": "تمت مراجعة الطلب" }
```

القيم المدعومة: `APPROVED`, `REJECTED`, `NEEDS_INFO`.

عند الموافقة فقط، يتحول دور المستخدم إلى SELLER أو DRIVER حسب نوع الطلب. الرفض وطلب استكمال البيانات لا يمنحان صلاحية جديدة.

## ملاحظات أمان

- كل مسارات الإدارة محمية بـ JWT ويتحقق الخادم من role=ADMIN.
- لا تضع JWT أو كلمات مرور في Git أو تشاركها في المحادثات.
- هذا الإصدار لا يرفع صور البطاقة أو يخزنها بعد. يجب إضافة تخزين خاص، صلاحيات تنزيل، سياسة احتفاظ، ومراجعة خصوصية قبل جمع أي مستندات هوية حقيقية.
- ترقية أول Admin تتم يدويًا في قاعدة بيانات موثوقة؛ لا يوجد endpoint عام لإنشاء Admin.
