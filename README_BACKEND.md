# WeFlow — البنية الخلفية (Backend) بـ Prisma

## الوضع الحالي
- الموقع المنشور على **GitHub Pages** نسخة ثابتة (Static): تعمل بالكامل في المتصفح (localStorage لكل جهاز).
- **GitHub Pages لا يشغّل Prisma ولا أي خادم Node.** Prisma يحتاج خادم Node حيًا مثل:
  - Render / Vercel / Fly.io / أي VPS يشغّل Node.js.
- النسخة الثابتة على GitHub Pages **تبقى الـ fallback المحلي** وتعمل دون أي خادم.

## ما المجهّز هنا
- `prisma/schema.prisma` — نماذج: Company (slug فريد)، User، Client، Devis + DevisItem، Invoice، Contract، Employee، InventoryItem، Supplier — كلها بـ `companyId` لعزل المؤسسات.
- `supabase/migration_tenants_devis.sql` — نفس البنية بلغة SQL + RLS (مسودة للمراجعة، لم تُطبَّق على قاعدة حية).
- `.env.example` — روابط Pooler لمشروع `mdqkqpytgftaqrooxiwf` مع **[YOUR-PASSWORD]** فقط، لا توجد أي كلمة سر حقيقية.

## خطوات التفعيل (عند توفر الخادم وكلمة المرور)
```bash
npm install prisma --save-dev
npx prisma init
# ضع DATABASE_URL و DIRECT_URL في .env.local (لا ترفعه إلى GitHub)
npx prisma migrate dev --name init_weflow_tenants
npx prisma generate
```

## قيد صريح
الحفظ الحالي **محلي لكل جهاز/متصفح** على GitHub Pages. المزامنة بين الأجهزة تتطلب تشغيل الخادم أعلاه أو تطبيق Supabase بعد مراجعة الـ migration.
