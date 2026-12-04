# لَفّة | LAFFA
**بين البايع والشاري لَفّة**

منصة مصرية للتجارة المحلية والتوصيل. هذا المستودع هو بداية التنفيذ الفعلي بنظام Monorepo، ويضم تطبيق Flutter الرئيسي، تطبيق الإدارة، وBackend مبنيًا بـ NestJS وPostgreSQL.

## بنية المشروع
- `apps/mobile`: تطبيق Flutter للمستخدم والبائع والسائق.
- `apps/admin`: تطبيق Flutter مستقل للإدارة.
- `apps/api`: NestJS REST API + Prisma, authentication, join applications, and protected admin review endpoints.
- `infra`: خدمات التشغيل المحلية.

## المتطلبات
- Node.js 20+
- Flutter stable
- Docker + Docker Compose
- PostgreSQL (يتم تشغيله محليًا عبر Compose)

## تشغيل الـ Backend
1. انسخ `.env.example` إلى `.env` داخل `apps/api`.
2. شغّل قاعدة البيانات من جذر المشروع: `docker compose up -d`.
3. من `apps/api`: `npm install`
4. نفّذ: `npx prisma generate` ثم `npx prisma migrate dev --name init`
5. شغّل: `npm run start:dev`

الـ API يعمل افتراضيًا على `http://localhost:3000/api`.

## تشغيل تطبيق Flutter
من كل مجلد تطبيق:
```bash
flutter pub get
flutter run
```
اضبط عنوان الـ API في ملف الإعدادات قبل التشغيل على جهاز حقيقي.

## ملاحظات مهمة
- التسجيل كبائع أو سائق ينشئ طلب انضمام بحالة قيد المراجعة؛ لا تُمنح صلاحيات الدور قبل اعتماد الإدارة. أضيفت واجهات محمية لعرض الطلبات ومراجعتها: راجع `docs/ADMIN_API_TESTING.md`.
- ملفات الهوية والمستندات يجب أن تُخزّن في Private Object Storage في بيئة الإنتاج، وليس في مجلد عام.
- لا تضع أسرارًا أو مفاتيح حقيقية في Git. استخدم متغيرات البيئة.
- المشروع حاليًا أساس تنفيذي قابل للتوسعة، وليس ادعاءً بأن جميع خصائص التجارة والمدفوعات والخرائط والشات الفوري أصبحت مكتملة. راجع `docs/ROADMAP.md`.

## الهوية البصرية
- Light Kashmiri: `#F3E8ED`
- Dark Purple: `#493052`
- اللغة الأساسية: العربية مع RTL.
