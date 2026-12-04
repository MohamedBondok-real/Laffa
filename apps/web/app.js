const API = localStorage.getItem('laffa_api') || 'http://localhost:3000/api';
const $ = (s) => document.querySelector(s);
let token = sessionStorage.getItem('laffa_token') || '';
let currentUser = JSON.parse(sessionStorage.getItem('laffa_user') || 'null');
let mode = 'user';

function toast(message, bad=false) {
  const el = $('#toast'); el.textContent = message; el.className = 'toast show' + (bad ? ' bad' : '');
  clearTimeout(window.__toastTimer); window.__toastTimer = setTimeout(() => el.className='toast', 3800);
}
async function request(path, options={}) {
  const response = await fetch(API + path, {
    ...options,
    headers: {'Content-Type':'application/json', ...(token ? {Authorization:'Bearer '+token}:{}), ...(options.headers||{})}
  });
  const data = response.status === 204 ? null : await response.json().catch(()=>null);
  if (!response.ok) throw new Error(Array.isArray(data?.message) ? data.message.join('، ') : (data?.message || 'حصل خطأ في الاتصال بالخدمة'));
  return data;
}
function setSession(data) {
  token = data.accessToken; currentUser = data.user;
  sessionStorage.setItem('laffa_token', token); sessionStorage.setItem('laffa_user', JSON.stringify(currentUser));
}
function logout() {
  token=''; currentUser=null; sessionStorage.removeItem('laffa_token'); sessionStorage.removeItem('laffa_user');
  render();
}
function showAuth(register=false) {
  $('#app').innerHTML = `
  <section class="auth-wrap"><div class="auth-card">
    <button class="back-link" id="back">← رجوع</button>
    <div class="brand-mark small">لَفّة</div><p class="eyebrow">بين البايع والشاري لَفّة</p>
    <h1>${register?'حساب جديد':'نورت لَفّة'}</h1><p class="muted">${register?'ابدأ بحسابك، وتقدر تقدم بعد كده كبائع أو سائق.':'سجّل دخولك علشان تتابع حسابك وطلباتك.'}</p>
    <form id="auth-form">
      ${register?'<label>الاسم بالكامل<input name="fullName" required minlength="3" placeholder="اكتب اسمك"></label>':''}
      <label>رقم الموبايل<input name="phone" required minlength="8" autocomplete="tel" placeholder="01xxxxxxxxx"></label>
      ${register?'<label>البريد الإلكتروني <span class="muted">(اختياري)</span><input name="email" type="email" placeholder="name@example.com"></label>':''}
      <label>كلمة المرور<input name="password" required minlength="8" type="password" placeholder="8 أحرف على الأقل"></label>
      <button class="primary full" type="submit">${register?'إنشاء الحساب':'تسجيل الدخول'}</button>
    </form>
    <p class="switch-auth">${register?'عندك حساب؟ <a id="switch">سجّل دخول</a>':'لسه جديد؟ <a id="switch">أنشئ حساب</a>'}</p>
    <p class="api-note">الاتصال بالخادم: ${API}</p>
  </div></section>`;
  $('#back').onclick=render;
  $('#switch').onclick=()=>showAuth(!register);
  $('#auth-form').onsubmit=async e=>{
    e.preventDefault(); const form=Object.fromEntries(new FormData(e.currentTarget).entries());
    if (register && !String(form.email || '').trim()) delete form.email;
    const btn=e.currentTarget.querySelector('button'); btn.disabled=true; btn.textContent='لحظة واحدة...';
    try { setSession(await request(register?'/auth/register':'/auth/login',{method:'POST',body:JSON.stringify(form)})); render(); }
    catch(err){toast(err.message,true);btn.disabled=false;btn.textContent=register?'إنشاء الحساب':'تسجيل الدخول';}
  };
}
function render() {
  if (!token || !currentUser) { showLanding(); return; }
  if (currentUser.role==='ADMIN') { showAdmin(); return; }
  showHome();
}
function showLanding() {
  $('#app').innerHTML = `
  <header class="topbar"><a class="brand" href="#"><span class="brand-icon">لَ</span> لَفّة</a><div><button class="ghost" id="login">دخول</button><button class="primary" id="register">حساب جديد</button></div></header>
  <main class="hero">
    <div class="hero-copy"><span class="pill">منطقتك كلها في مكان واحد</span><h1>بين البايع والشاري<br><em>لَفّة</em></h1>
    <p>اكتشف المتاجر القريبة منك، اطلب احتياجاتك، وخلي التوصيل علينا. منصة محلية بتجمع الناس والخدمات في تجربة واحدة.</p>
    <div class="hero-actions"><button class="primary big" id="start">ابدأ لَفّتك</button><button class="outline big" id="seller">انضم كبائع أو سائق</button></div>
    <div class="trust-row"><span>✦ مجتمع محلي</span><span>✦ طلبات انضمام بمراجعة الإدارة</span><span>✦ تجربة عربية</span></div></div>
    <div class="hero-art"><div class="orbit orbit-one"></div><div class="orbit orbit-two"></div><div class="hero-logo">لَفّة</div><div class="float-card card-a">🛍️ <span>متاجر من حواليك</span></div><div class="float-card card-b">🛵 <span>توصيل أسهل</span></div><div class="float-card card-c">📍 <span>كل حاجة قريبة</span></div></div>
  </main>
  <section class="features"><article><b>01</b><h3>تسوّق محلي</h3><p>اكتشف المنتجات والخدمات من أصحاب المشاريع القريبة.</p></article><article><b>02</b><h3>انضم كشريك</h3><p>قدّم كبائع أو سائق، والإدارة تراجع طلبك قبل تفعيل الصلاحية.</p></article><article><b>03</b><h3>حسابك في مكانه</h3><p>تابع طلبات الانضمام وحالة كل طلب من حسابك.</p></article></section>
  <footer>لَفّة © 2026 — بين البايع والشاري لَفّة</footer>`;
  $('#login').onclick=()=>showAuth(false); $('#register').onclick=()=>showAuth(true);
  $('#start').onclick=()=>showAuth(true); $('#seller').onclick=()=>showAuth(true);
}
async function showHome() {
  $('#app').innerHTML = `
  <header class="topbar"><a class="brand"><span class="brand-icon">لَ</span> لَفّة</a><div class="user-tools"><span class="user-name">${escapeHtml(currentUser.fullName||'مستخدم لَفّة')}</span><button class="ghost" id="logout">خروج</button></div></header>
  <main class="dashboard"><section class="welcome-panel"><div><span class="pill light">مساحتك في لَفّة</span><h1>أهلاً بيك، ${escapeHtml(currentUser.fullName||'')}</h1><p>حسابك جاهز. اختار إزاي تحب تكون جزء من مجتمع لَفّة.</p></div><div class="welcome-symbol">لَفّة</div></section>
  <h2>انضم لمجتمع لَفّة</h2><div class="join-grid">
    <article class="join-card"><div class="join-icon">🏪</div><h3>عندك متجر أو مشروع؟</h3><p>قدّم طلب انضمام كبائع، وبعد موافقة الإدارة تقدر تبدأ.</p><button class="primary" id="join-seller">قدّم كبائع</button></article>
    <article class="join-card"><div class="join-icon">🛵</div><h3>عايز تشتغل كسائق؟</h3><p>قدّم بيانات الانضمام لفريق التوصيل وانتظر مراجعة الإدارة.</p><button class="primary" id="join-driver">قدّم كسائق</button></article>
  </div><section class="history"><div class="section-head"><div><span class="eyebrow">متابعة</span><h2>طلبات الانضمام</h2></div><button class="outline" id="refresh">تحديث</button></div><div id="my-applications" class="application-list"><div class="loading">بنحمّل طلباتك...</div></div></section>
  <p class="future-note">المتاجر والمنتجات والشراء والتوصيل الفعلي ما زالت ضمن مراحل التطوير التالية.</p></main>`;
  $('#logout').onclick=logout; $('#join-seller').onclick=()=>showJoin('SELLER'); $('#join-driver').onclick=()=>showJoin('DRIVER');
  $('#refresh').onclick=loadMine; await loadMine();
}
async function loadMine() {
  const box=$('#my-applications'); if(!box)return; box.innerHTML='<div class="loading">بنحمّل طلباتك...</div>';
  try {
    const rows=await request('/applications/mine');
    box.innerHTML=rows.length?rows.map(a=>`<article class="application-row"><div><b>${a.type==='SELLER'?'طلب بائع':'طلب سائق'}</b><small>تاريخ التقديم: ${new Date(a.createdAt).toLocaleDateString('ar-EG')}</small>${a.reviewNote?'<small>ملاحظة الإدارة: '+escapeHtml(a.reviewNote)+'</small>':''}</div><span class="status ${a.status.toLowerCase()}">${statusLabel(a.status)}</span></article>`).join(''):'<div class="empty">لسه مفيش طلبات. تقدر تقدم من البطاقات اللي فوق.</div>';
  } catch(e){box.innerHTML='<div class="empty">'+escapeHtml(e.message)+'</div>';}
}
function showJoin(type) {
  const seller=type==='SELLER';
  $('#app').innerHTML=`<main class="form-page"><button class="back-link" id="cancel">← رجوع للحساب</button><section class="form-card"><span class="eyebrow">طلب انضمام جديد</span><h1>${seller?'انضم كبائع':'انضم كسائق'}</h1><p class="muted">املأ البيانات الأساسية. طلبك هيتبعت للإدارة للمراجعة.</p>
  <form id="join-form"><label>الاسم بالكامل<input name="fullName" required minlength="3" value="${escapeHtml(currentUser.fullName||'')}"></label><label>المنطقة أو المدينة<input name="city" required placeholder="مثال: طنطا"></label><label>${seller?'اسم المتجر':'نوع المركبة'}<input name="details" required placeholder="${seller?'اسم المتجر ونوع المنتجات':'مثال: دراجة نارية'}"></label><button class="primary full" type="submit">إرسال الطلب</button></form>
  <p class="privacy-note">تنبيه: رفع صور الهوية والتحقق منها غير متاحين في النسخة الحالية. لا تدخل الرقم القومي أو ترفع صور بطاقات هنا.</p></section></main>`;
  $('#cancel').onclick=showHome;
  $('#join-form').onsubmit=async e=>{e.preventDefault();const f=Object.fromEntries(new FormData(e.currentTarget).entries());const btn=e.currentTarget.querySelector('button');btn.disabled=true;btn.textContent='جاري الإرسال...';
    try{await request('/applications',{method:'POST',body:JSON.stringify({type,payload:f})});toast('تم إرسال طلبك للإدارة');showHome();}
    catch(err){toast(err.message,true);btn.disabled=false;btn.textContent='إرسال الطلب';}
  };
}
async function showAdmin() {
  $('#app').innerHTML=`<header class="topbar"><a class="brand"><span class="brand-icon">لَ</span> لَفّة <small>الإدارة</small></a><div class="user-tools"><span class="user-name">${escapeHtml(currentUser.fullName||'Admin')}</span><button class="ghost" id="logout">خروج</button></div></header>
  <main class="dashboard"><section class="welcome-panel admin-panel"><div><span class="pill light">لوحة التحكم</span><h1>إدارة طلبات الانضمام</h1><p>راجع طلبات البائعين والسائقين واتخذ قرار المراجعة.</p></div><div class="welcome-symbol">⚙</div></section>
  <section class="history"><div class="section-head"><div><span class="eyebrow">إدارة الشركاء</span><h2>طلبات الانضمام</h2></div><button class="outline" id="admin-refresh">تحديث</button></div>
  <div class="filters"><button class="filter active" data-filter="">الكل</button><button class="filter" data-filter="PENDING">قيد المراجعة</button><button class="filter" data-filter="APPROVED">مقبول</button><button class="filter" data-filter="REJECTED">مرفوض</button><button class="filter" data-filter="NEEDS_INFO">بيانات إضافية</button></div><div id="admin-list" class="application-list"><div class="loading">تحميل الطلبات...</div></div></section></main>`;
  $('#logout').onclick=logout; $('#admin-refresh').onclick=loadAdmin;
  document.querySelectorAll('[data-filter]').forEach(b=>b.onclick=()=>{document.querySelectorAll('[data-filter]').forEach(x=>x.classList.remove('active'));b.classList.add('active');loadAdmin(b.dataset.filter);});
  await loadAdmin();
}
async function loadAdmin(status='') {
  const box=$('#admin-list');if(!box)return;box.innerHTML='<div class="loading">بنحمّل الطلبات...</div>';
  try{const rows=await request('/admin/applications'+(status?'?status='+status:''));box.innerHTML=rows.length?rows.map(a=>{const p=a.payload||{};const pending=['PENDING','NEEDS_INFO'].includes(a.status);return `<article class="admin-row"><div class="admin-row-head"><div><span class="type-tag">${a.type==='SELLER'?'بائع':'سائق'}</span><span class="status ${a.status.toLowerCase()}">${statusLabel(a.status)}</span></div><small>${new Date(a.createdAt).toLocaleString('ar-EG')}</small></div><h3>${escapeHtml(a.user?.fullName||p.fullName||'بدون اسم')}</h3><p>📞 ${escapeHtml(a.user?.phone||'—')}　 ·　 📍 ${escapeHtml(p.city||'—')}</p><p class="muted">${escapeHtml(p.details||'')}</p>${a.reviewNote?'<p class="muted">ملاحظة سابقة: '+escapeHtml(a.reviewNote)+'</p>':''}${pending?'<div class="review-actions"><button class="danger" data-review="REJECTED" data-id="'+a.id+'">رفض الطلب</button><button class="primary" data-review="APPROVED" data-id="'+a.id+'">قبول وتفعيل الدور</button></div>':''}</article>`;}).join(''):'<div class="empty">مفيش طلبات في الحالة دي.</div>';
    box.querySelectorAll('[data-review]').forEach(b=>b.onclick=()=>reviewApplication(b.dataset.id,b.dataset.review,status));
  }catch(e){box.innerHTML='<div class="empty error-box">'+escapeHtml(e.message)+'<br><small>تأكد إنك داخل بحساب ADMIN.</small></div>';}
}
async function reviewApplication(id,status,filter) {
  if(!confirm(status==='APPROVED'?'تأكيد قبول الطلب وتفعيل صلاحية الحساب؟':'تأكيد رفض الطلب؟'))return;
  try{await request('/admin/applications/'+id+'/review',{method:'PATCH',body:JSON.stringify({status})});toast(status==='APPROVED'?'تم قبول الطلب وتفعيل الدور':'تم رفض الطلب');await loadAdmin(filter);}
  catch(e){toast(e.message,true);}
}
function statusLabel(s){return ({PENDING:'قيد المراجعة',APPROVED:'مقبول',REJECTED:'مرفوض',NEEDS_INFO:'مطلوب بيانات إضافية',SUSPENDED:'موقوف'})[s]||s;}
function escapeHtml(v){return String(v??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));}
render();
