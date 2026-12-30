export default function MerchantHome() {
  return (
    <main className="shell">
      <header><div className="brand">قُرْب <span>لوحة التاجر</span></div><span className="pill">نسخة تأسيسية</span></header>
      <section className="hero"><p className="eyebrow">مرحباً بك في قُرْب</p><h1>متجرك أقرب إلى عملائك</h1><p>تابع الطلبات وأدر المنتجات والتوفر من مكان واحد.</p></section>
      <section className="grid">
        <article><small>الطلبات الجديدة</small><strong>—</strong><p>ستظهر بعد ربط حساب متجرك.</p></article>
        <article><small>مبيعات اليوم</small><strong>—</strong><p>بيانات حقيقية بعد تفعيل API.</p></article>
        <article><small>المنتجات النشطة</small><strong>—</strong><p>أضف منتجاتك بعد اعتماد الفرع.</p></article>
      </section>
      <section className="panel"><h2>الخطوة التالية</h2><p>سيتم تفعيل الدخول والصلاحيات وإدارة المنتجات والطلبات بعد إكمال وحدات المصادقة والكتالوج في الخادم.</p></section>
    </main>
  );
}
