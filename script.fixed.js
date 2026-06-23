// Gestion des étapes et des choix
const show = id => { document.querySelectorAll('.card').forEach(c => c.classList.remove('active')); document.getElementById(id).classList.add('active'); }
let state = { meal: '', day: '', month: '' };

// Step1: deux boutons Oui
document.querySelectorAll('.yes').forEach(b => b.addEventListener('click', () => { show('step2'); }));

// Step2: choix repas
const choices = document.querySelectorAll('.choice');
const otherBtn = document.getElementById('otherBtn');
const otherInput = document.getElementById('otherInput');
const next2 = document.getElementById('next2');

choices.forEach(btn => {
  btn.addEventListener('click', () => {
    choices.forEach(c => c.classList.remove('selected'));
    btn.classList.add('selected');
    if (btn.id === 'otherBtn') {
      otherInput.style.display = 'block';
      otherInput.value = '';
      state.meal = '';
      next2.disabled = true;
      otherInput.focus();
    } else {
      otherInput.style.display = 'none';
      state.meal = btn.textContent.trim();
      next2.disabled = false;
    }
  });
});

otherInput.addEventListener('input', () => {
  const v = otherInput.value.trim();
  state.meal = v;
  next2.disabled = v === '';
});

next2.addEventListener('click', () => {
  if (!state.meal) return;
  show('step3');
});

// Step3: jour/mois
const daySel = document.getElementById('day');
const monthSel = document.getElementById('month');
const next3 = document.getElementById('next3');

// remplir jours
for (let d = 1; d <= 31; d++) {
  const opt = document.createElement('option');
  opt.value = String(d).padStart(2, '0');
  opt.textContent = d;
  daySel.appendChild(opt);
}

function checkDate() {
  state.day = daySel.value;
  state.month = monthSel.value;
  next3.disabled = !(state.day && state.month);
}

daySel.addEventListener('change', checkDate);
monthSel.addEventListener('change', checkDate);

// overlay & submissions
const overlay = document.getElementById('overlay');
const emojiContainer = document.getElementById('emojiContainer');
const modal = document.getElementById('modal');
const submissionsList = document.getElementById('submissionsList');
const authCode = document.getElementById('authCode');
const authBtn = document.getElementById('authBtn');
const viewBtn = document.getElementById('viewBtn');
const closeModal = document.getElementById('closeModal');

function saveSubmission(entry){
  try{
    const key = 'submissions_v1';
    const raw = localStorage.getItem(key);
    const arr = raw ? JSON.parse(raw) : [];
    arr.push(entry);
    while(arr.length>50) arr.shift();
    localStorage.setItem(key, JSON.stringify(arr));
  }catch(e){console.error('save err',e)}
}

function loadSubmissions(){
  try{
    const raw = localStorage.getItem('submissions_v1');
    return raw?JSON.parse(raw):[];
  }catch(e){return[]}
}

function showOverlay(){
  emojiContainer.innerHTML='';
  overlay.classList.remove('hidden');
  // create moving emojis (broken hearts and middle fingers)
  const symbols = ['💔','🖕'];
  for(let i=0;i<8;i++){
    const el = document.createElement('div');
    el.className = 'emoji move';
    el.textContent = symbols[i%2];
    // random vertical position
    const top = 10 + Math.round(Math.random()*70);
    el.style.top = top+'%';
    el.style.left = '-20%';
    const duration = 3000 + Math.round(Math.random()*2500);
    el.style.animationDuration = duration+'ms';
    // stagger delays
    el.style.animationDelay = (i*200)+'ms';
    // slight wiggle for hearts
    if(symbols[i%2]==='💔') el.classList.add('wiggle');
    emojiContainer.appendChild(el);
  }
  // hide after 4s
  setTimeout(()=>{overlay.classList.add('hidden'); show('summary');},4200);
}

next3.addEventListener('click', () => {
  if (!(state.day && state.month)) return;
  // save submission
  const entry = { meal: state.meal, day: state.day, month: state.month, ts: new Date().toISOString() };
  saveSubmission(entry);
  // show overlay with message and animations
  showOverlay();
  // update summary text for after overlay
  document.getElementById('summaryText').textContent = `Tu as choisi: ${state.meal} — Disponible le ${parseInt(state.day)}/${state.month}`;
});

// Auth: simple code check (1234)
let authed = false;
authBtn.addEventListener('click', ()=>{
  if(authCode.value.trim() === '1234'){
    authed = true;
    viewBtn.disabled = false;
    authBtn.textContent = 'Connecté';
    authBtn.disabled = true;
    authCode.disabled = true;
    // open modal immediately
    openSubmissions();
  } else {
    alert('Code incorrect');
  }
});

viewBtn.addEventListener('click', ()=>{
  if(!authed) return alert('Entrez le code');
  openSubmissions();
});

function openSubmissions(){
  const arr = loadSubmissions();
  submissionsList.innerHTML = '';
  if(arr.length===0){
    const li = document.createElement('li'); li.textContent = 'Aucune soumission'; submissionsList.appendChild(li);
  } else {
    // show latest first
    arr.slice().reverse().forEach(s=>{
      const li = document.createElement('li');
      const d = new Date(s.ts);
      li.textContent = `${d.toLocaleString()} — ${s.meal} — ${parseInt(s.day)}/${s.month}`;
      submissionsList.appendChild(li);
    })
  }
  modal.classList.remove('hidden');
}

closeModal.addEventListener('click', ()=>{modal.classList.add('hidden');});

// close modal on outside click
modal.addEventListener('click', (e)=>{ if(e.target===modal) modal.classList.add('hidden'); });
