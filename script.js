// Gestion des étapes et des choix
const show = id => document.querySelectorAll('.card').forEach(c=>c.classList.remove('active')) || document.getElementById(id).classList.add('active')
let state = {meal:'', day:'', month:''}
nd = ()=>{};
// Step1: deux boutons Ouindocument.querySelectorAll('.yes').forEach(b=>b.addEventListener('click',()=>{show('step2')}))
n// Step2: choix repasnconst choices = document.querySelectorAll('.choice')
const otherBtn = document.getElementById('otherBtn')
const otherInput = document.getElementById('otherInput')
const next2 = document.getElementById('next2')
choices.forEach(btn=>{
  btn.addEventListener('click', ()=>{
    choices.forEach(c=>c.classList.remove('selected'))
    btn.classList.add('selected')
    if(btn.id === 'otherBtn'){
      otherInput.style.display = 'block'
      otherInput.value = ''
      state.meal = ''
      next2.disabled = true
      otherInput.focus()
    } else {
      otherInput.style.display = 'none'
      state.meal = btn.textContent.trim()
      next2.disabled = false
    }
  })
})
otherInput.addEventListener('input', ()=>{
  const v = otherInput.value.trim()
  state.meal = v
  next2.disabled = v === ''
})
next2.addEventListener('click', ()=>{
  if(!state.meal) return
  show('step3')
})
n// Step3: jour/moisnconst daySel = document.getElementById('day')
const monthSel = document.getElementById('month')
const next3 = document.getElementById('next3')
// remplir joursnfor(let d=1;d<=31;d++){
  const opt = document.createElement('option')
  opt.value = String(d).padStart(2,'0')
  opt.textContent = d
  daySel.appendChild(opt)
}
function checkDate(){
  state.day = daySel.value
  state.month = monthSel.value
  next3.disabled = !(state.day && state.month)
}
daySel.addEventListener('change', checkDate)
monthSel.addEventListener('change', checkDate)
next3.addEventListener('click', ()=>{
  if(!(state.day && state.month)) return
  show('summary')
  document.getElementById('summaryText').textContent = `Tu as choisi: ${state.meal} — Disponible le ${parseInt(state.day)}/${state.month}`
})
