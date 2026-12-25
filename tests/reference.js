// Verification model only. Does not execute MoonBit.
function seconds(s) {
  let whole = 0
  let frac = -1
  let positive = false
  for (let c of s) {
    if (c == '.' && frac < 0) {
      frac = 0
    } else if (c >= '0' && c <= '9') {
      if (c != '0') { positive = true }
      if (frac < 0) { whole += 1 } else { frac += 1 }
    } else {
      return false
    }
  }
  return whole > 0 && positive && frac != 0 && frac <= 3
}

function validate(csv) {
  let cols = ["event", "round", "heat", "bib", "name", "status", "time_s"]
  let errors = []
  let seen = new Map()
  let rows = 0
  let header = false
  let fields = []
  let buf = {s:'',write_char(c){this.s+=c},to_string(){return this.s},reset(){this.s=''}}
  let state = 0 // 0 字段开始，1 普通，2 引号内，3 引号后
  let line = 1
  let start = 1
  let cr = false
  let cs = Array.from(csv)
  let end = cs.length + 1
  for(let i=0;i<end;i++) {
    let c = i == cs.length ? '\n' : cs[i]
    if (i == 0 && c == '\u{feff}') { continue }
    let skip = cr && c == '\n'
    cr = c == '\r'
    if (skip && i < cs.length) { continue }
    let nl = cr || c == '\n'
    let col = fields.length + 1
    if (state == 2) {
      if (c == '"') {
        state = 3
      } else if (nl) {
        if (i == cs.length) {
          errors.push(`${start}:${col}:UNCLOSED`)
          return errors
        }
        buf.write_char('\n')
        line += 1
      } else {
        buf.write_char(c)
      }
      continue
    }
    if (c == '"' && (state == 0 || state == 3)) {
      if (state == 3) { buf.write_char('"') }
      state = 2
      continue
    }
    if (!nl && c != ',') {
      if (state == 3 || c == '"') {
        errors.push(`${line}:${col}:QUOTE`)
        return errors
      }
      buf.write_char(c)
      state = 1
      continue
    }
    if (nl && state == 0 && fields.length == 0) {
      line += 1
      start = line
      continue
    }
    fields.push(buf.to_string().trim())
    buf.reset()
    state = 0
    if (!nl) { continue }
    let row = fields
    fields = []
    let n = start
    line += 1
    start = line
    if (!header) {
      if (JSON.stringify(row) != JSON.stringify(cols)) { return [`${n}:0:HEADER`] }
      header = true
      continue
    }
    rows += 1
    if (row.length != 7) {
      errors.push(`${n}:0:WIDTH:${row.length}`)
      continue
    }
    for(let j=0;j<6;j++) {
      if (row[j] == "") { errors.push(`${n}:${j + 1}:MISSING`) }
    }
    if (row[0] != "" && row[1] != "" && row[2] != "" && row[3] != "") {
      let key = JSON.stringify([row[0],row[1],row[2],row[3]])
      let first = seen.get(key); {
        if(first != null) errors.push(`${n}:4:DUP:${first}`)
        else seen.set(key,n)
      }
    }
    let t = row[6]
    switch(row[5]) {
      case "OK": {
        if (t == "") { errors.push(`${n}:7:MISSING`) } else if (!seconds(t)) { errors.push(`${n}:7:TIME`) }
      }
      break; case "DNS": case "DNF": if (t != "") { errors.push(`${n}:7:CONFLICT`) }
      break; case "": break;
      default: errors.push(`${n}:6:STATUS`)
    }
  }
  if (!header) { return ["1:0:HEADER"] }
  if (rows == 0) { return ["0:0:NO_DATA"] }
  return errors
}
const load = k => { if (k === 'trackHeader') return 'event,round,heat,bib,name,status,time_s'; throw Error(k) }
function extraTests(val){
const eq=(r,e)=>JSON.stringify(r)==JSON.stringify(e)
let runs=0; const fail=[]
function test(s,e){let a=val(s);runs++;if(!eq(a,e)&&fail.length<3)fail.push({s:s.slice(0,100),e,a})}
const h=load('trackHeader'), enc=t=>'"'+t.replaceAll('"','""')+'"'
for(const nl of ['\r','\r\n','\n']){
for(const name of ['Li','张三','"','全,名','A\nB','俱乐部 "𠮷",\n第二组','B\n\nC',' 🏅 ']){
for(const field of ['100m','"接力",甲','赛事\n组']){
for(const [s,v,err] of [['OK','10.002',''],['DNS','',''],['DNF','',''],['DNS','0','CONFLICT'],['DNF','9.0','CONFLICT'],['OK','','MISSING'],['OK','0','TIME'],['OK','1e2','TIME'],['DQ','','STATUS']]){
  const header = '\uFEFF'+h.split(',').map(enc).join(',')+nl
  const data = [field,'R1','1','004',name,s,v].map(x=>enc(x.replaceAll('\n',nl))).join(',')
  const data2 = [field,'R1','1','004','B','OK','11'].map(x=>enc(x.replaceAll('\n',nl))).join(',')
  const errs=err?['2:'+(err=='STATUS'?6:7)+':'+err]:[]
  test(header+data, errs)
  const dupLine=3+(name+field).split('\n').length-1
  test(header+data+nl+data2+nl,[...errs,dupLine+':4:DUP:2'])
}}}}
const bases=['','0','1','12','00','001','11.43','-1','.2','1e3','+2','-0','.','10.','6.254','10.0001','3:21','３','0.00','99a','0.0001','0.000','11.003','12 3','10.8','1.0000']
for(const x of bases)for(const y of bases){
 const s=x+y;
 const ok=/^[0-9]+(?:\.[0-9]{1,3})?$/.test(s)&&/[1-9]/.test(s)
 test(h+'\n100m,F,1,1,A,OK,'+s,ok?[]:[s?'2:7:TIME':'2:7:MISSING'])
}
return {runs,fail}
}
const cases = require('./cases.json')
for (const [i, row] of cases.entries()) {
  const got = validate(row.csv)
  if (JSON.stringify(got) !== JSON.stringify(row.expected)) throw Error('Case '+(i+1)+': '+JSON.stringify(got))
}
const out = extraTests(validate)
if (out.fail.length) throw Error(JSON.stringify(out.fail))
console.log(cases.length + ' fixed, '+out.runs+' generated cases passed (JS only)')
