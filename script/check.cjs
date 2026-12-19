const inset=0
const assert=require('node:assert/strict'),fs=require('node:fs')
const src=fs.readFileSync('source/Daybook.mc','utf8')
const recent=eval('('+src.slice(src.indexOf('function recent'),src.indexOf('function readField'))+')')
function history(...args){return {next:()=>args.length?{data:args.shift()}:null}}
assert.equal(recent(history(null,-1,-2,101,0,5),0,100).data,0)
assert.equal(recent(history(null,-1,34),0,100).data,34)
assert.equal(recent(history(null,-1),0,100),null)
assert.equal(recent(history(0,null,255,74,65),1,254).data,74)
assert.equal(recent(history(84,60),1,254).data,84)
const sky=eval('('+src.slice(src.indexOf('function sky'),src.indexOf('function stepBox'))+')')

let icon
function symbol(id){icon=id}
for(const night of [false,true])for(let c=0;c<53;c++){
 sky(c,night)
 assert.equal([8,9,10,11].includes(icon),[0,1,22,23,40,52].includes(c))
 assert.equal(icon===13,[3,11,13,14,15,24,25,26,27,31,45,49].includes(c))
}
const box=eval('('+src.slice(src.indexOf('function stepBox'),src.indexOf('// A gap'))+')')
for(let count=0;count<=65;count++){
 let total=0
 for(let index=0;index<5;index++){box(index,count-index*12);total+=icon-18}
 assert.equal(total,Math.min(count,60))
}
console.log('Weather, sensor and partial fill tests passed')

let lastRise=null,lastSet=null
const isNight=eval('('+src.slice(src.indexOf('function useNight'),src.indexOf('function darkForTheme'))+')')
const choose=eval('('+src.slice(src.indexOf('function darkForTheme'),src.indexOf('function applyTheme'))+')')
for(const night of [true,false]){
 assert.equal(choose(0,night),night)
 assert.equal(choose(1,night),false)
 assert.equal(choose(2,night),true)
 assert.equal(choose(null,night),night)
 assert.equal(choose(99,night),night)
}
console.log('Automatic, Light and Dark theme checks passed')
assert.equal(isNight(null,null,3),false)
for(const [minute,expected] of [[0,true],[401,true],[402,false],[1036,false],[1037,true],[1439,true]]){
 assert.equal(isNight(402,1037,minute),expected)
 assert.equal(isNight(null,null,minute),expected)
}
assert.equal(isNight(410,1050,1040),false)
assert.equal(isNight(1200,300,0),false)
assert.equal(isNight(1200,300,300),true)
console.log('Solar theme boundaries passed')

{
 const body=src.slice(src.indexOf('function lean'),src.indexOf('function onUpdate'))
 .replaceAll('(tenths/10).toNumber()', 'Math.floor(tenths/10)')
 .replaceAll('((whole.length()*9)/2).toNumber()', 'Math.floor(whole.length*9/2)')
 .replaceAll('.size()', '.length').replaceAll('.length()', '.length').replaceAll('.toNumber()', '')
 const marks=[],ink=1,blue=2,red=3,gold=4,dark=false
 const mark=(...args)=>marks.push(args),pen=()=>{},symbol=mark,label=mark
 const d={drawLine:mark,fillCircle:mark,drawCircle:mark,fillRectangle:mark}
 const [field,bar]=eval('(()=>{'+body+';return [drawField,footer]})()')
 for(const x of [78,162]){
  function renderSlot(i,v,mi=true){marks.length=0;field(i,x,v,10,mi);return marks.slice()}
  for(const [v,id] of [[24,3],[25,4],[40,4],[41,5]])assert.equal(renderSlot(0,v)[0][0],id)
  for(const [v,mi,expected] of [[852950,true,['5','3','mi']],[852950,false,['8','5','km']],[12340000,false,['123','4','km']],[0,true,['0','0','mi']]]){
   assert.deepEqual(renderSlot(3,v,mi).filter(a=>typeof a[2]==='string').map(a=>a[2]),expected)
  }
  assert.deepEqual(renderSlot(7,0),[])
  assert.equal(renderSlot(6,72).length,2)
  for(const bpm of [null,50,72,130])assert.deepEqual(renderSlot(6,bpm).slice(0,-1),[[2,x-16,186]])
  for(const charge of [null,0,1,20,50,68,100]){
   const icon=renderSlot(1,charge).slice(0,-1)
   assert.deepEqual(icon.pop(),[53,x-16,186])
   assert.equal(icon.length,Math.ceil(charge/10))
  }
  for(const i of [1,4,5])assert.notDeepEqual(renderSlot(i,0).slice(0,-1),renderSlot(i,12).slice(0,-1))
  for(let i=0;i<7;i++)assert(renderSlot(i,null).some(a=>a[2]==='--'))
 }
 for(const n of [0,12,99,100]){
  marks.length=0;bar(true,n,86)
  assert.deepEqual(marks[0],[6,83,210])
  assert.deepEqual(marks[1],[n>0?49:48,n>0?106:105,210])
  assert.deepEqual(marks.filter(a=>typeof a[2]==='string'),[[152,210,'86%',0.18]])

 }
 for(const b of [5,86,100])for(const connected of [true,false])for(const n of [0,1]){
  marks.length=0;bar(connected,n,b)
  const [bt,bell,battery,pct]=marks
  assert.equal(bt[0],connected?6:7)
  assert.equal(bell[1]-(n?9:7)-bt[1]-(connected?5:7)-1,n?8:9)
  assert(battery[1]-8-bell[1]-(n?8:4)>=6)
  assert.equal(pct[0]-battery[1],b===100?25:b<10?18:22)
 }
 console.log('Both fields and notification checks passed')
}

// Moving the content must move both bitmap origins and their clip windows.
// Check against the original face in local coordinates, including edge cases.
{
 const calls=[]
 let inset=0, dark=false, clockStrip=1, letters=1, art=1
 const d={
  setClip:(x,y,w,h)=>calls.push(['clip',x-inset,y-inset,w,h]),
  drawBitmap:(x,y,b)=>calls.push(['bitmap',x-inset,y-inset,b]),
  clearClip:()=>{}
 }
 const extract=(name,end)=>eval('('+src.slice(src.indexOf('function '+name+'('),src.indexOf(end,src.indexOf('function '+name+'(')))
   .replaceAll('(n/8).toNumber()','Math.floor(n/8)')+')')
 const digit=extract('digit','// Pre-rendered')
 const symbol=extract('symbol','function sky')
 const arcPart=extract('arcPart','function symbol')
 for(const diameter of [240,260,280]){
  inset=(diameter-240)/2
  digit(49,110,2)
  symbol(53,146,186)
  arcPart(32,101,1)
  assert.deepEqual(calls.splice(0),[
   ['clip',23,80,52,60],['bitmap',-81,80,1],
   ['clip',135,175,22,22],['bitmap',25,-101,1],
   ['clip',32,7,69,48],['bitmap',32,-41,1]
  ])
 }
}
console.log('Bitmap placement checks passed at 240, 260 and 280 px')
