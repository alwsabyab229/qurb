const modules = ["إدارة المتاجر والفروع","إدارة المناديب ومناطق العمل","مناطق التوصيل ورسومها","الطلبات وحالات الدفع","الكوبونات والشكاوى","التقارير اليومية وسجل التدقيق"];

export default function AdminHome() {
  return (
    <main className="shell">
      <header><div className="brand">قُرْب <span>مركز الإدارة</span></div><span className="pill">مدينة إب · MVP</span></header>
      <section className="hero"><p className="eyebrow">لوحة التحكم المركزية</p><h1>إدارة تشغيل قُرْب</h1><p>إدارة آمنة ومركزية للمتاجر والمناديب والمناطق والطلبات.</p></section>
      <section className="grid">{modules.map((name) => <article key={name}><span className="dot"/><h2>{name}</h2><p>تتطلب تسجيل دخول وصلاحية مدير قبل إتاحة العمليات.</p></article>)}</section>
      <footer>واجهة تأسيسية — لا تعرض بيانات تشغيل وهمية أو معاملات مالية فعلية.</footer>
    </main>
  );
}
