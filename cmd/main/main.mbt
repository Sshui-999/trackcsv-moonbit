///|
extern "js" fn input() -> String =
  #|() => {
  #|  if (typeof process === "undefined")
  #|    return 'event,round,heat,bib,name,status,time_s\n100m,F,1,8,A,OK,11.43\n100m,F,1,8,B,DNF,0';
  #|  const fs = process.getBuiltinModule('node:fs');
  #|  return new TextDecoder('utf-8', {fatal:true, ignoreBOM:true}).decode(fs.readFileSync(0));
  #|}

///|
extern "js" fn invalid() -> Unit =
  #|() => { if (typeof process !== "undefined") process.exitCode = 1; }

///|
fn main {
  let errors = @lib.validate(input())
  if errors.length() == 0 {
    println("OK")
  } else {
    for e in errors {
      println(e)
    }
    invalid()
  }
}
