// Track CSV validation core.

///|
fn seconds(s : String) -> Bool {
  let mut whole = 0
  let mut frac = -1
  let mut positive = false
  for c in s.iter() {
    if c == '.' && frac < 0 {
      frac = 0
    } else if c >= '0' && c <= '9' {
      if c != '0' {
        positive = true
      }
      if frac < 0 {
        whole += 1
      } else {
        frac += 1
      }
    } else {
      return false
    }
  }
  whole > 0 && positive && frac != 0 && frac <= 3
}

///|
pub fn validate(csv : String) -> Array[String] {
  let cols = ["event", "round", "heat", "bib", "name", "status", "time_s"]
  let errors : Array[String] = []
  let seen : Map[(String, String, String, String), Int32] = Map([])
  let mut rows = 0
  let mut header = false
  let mut fields : Array[String] = []
  let buf = StringBuilder()
  let mut state = 0 // 0 字段开始，1 普通，2 引号内，3 引号后
  let mut line = 1
  let mut start = 1
  let mut cr = false
  let cs = csv.to_array()
  let end = cs.length() + 1
  for i in 0..<end {
    let c = if i == cs.length() { '\n' } else { cs[i] }
    if i == 0 && c == '\u{feff}' {
      continue
    }
    let skip = cr && c == '\n'
    cr = c == '\r'
    if skip && i < cs.length() {
      continue
    }
    let nl = cr || c == '\n'
    let col = fields.length() + 1
    if state == 2 {
      if c == '"' {
        state = 3
      } else if nl {
        if i == cs.length() {
          errors.push("\{start}:\{col}:UNCLOSED")
          return errors
        }
        buf.write_char('\n')
        line += 1
      } else {
        buf.write_char(c)
      }
      continue
    }
    if c == '"' && (state == 0 || state == 3) {
      if state == 3 {
        buf.write_char('"')
      }
      state = 2
      continue
    }
    if !nl && c != ',' {
      if state == 3 || c == '"' {
        errors.push("\{line}:\{col}:QUOTE")
        return errors
      }
      buf.write_char(c)
      state = 1
      continue
    }
    if nl && state == 0 && fields.length() == 0 {
      line += 1
      start = line
      continue
    }
    fields.push(buf.to_string().trim().to_owned())
    buf.reset()
    state = 0
    if !nl {
      continue
    }
    let row = fields
    fields = []
    let n = start
    line += 1
    start = line
    if !header {
      if row != cols {
        return ["\{n}:0:HEADER"]
      }
      header = true
      continue
    }
    rows += 1
    if row.length() != 7 {
      errors.push("\{n}:0:WIDTH:\{row.length()}")
      continue
    }
    for j in 0..<6 {
      if row[j] == "" {
        errors.push("\{n}:\{j + 1}:MISSING")
      }
    }
    if row[0] != "" && row[1] != "" && row[2] != "" && row[3] != "" {
      let key = (row[0], row[1], row[2], row[3])
      match seen.get(key) {
        Some(first) => errors.push("\{n}:4:DUP:\{first}")
        None => seen[key] = n
      }
    }
    let t = row[6]
    match row[5] {
      "OK" =>
        if t == "" {
          errors.push("\{n}:7:MISSING")
        } else if !seconds(t) {
          errors.push("\{n}:7:TIME")
        }
      "DNS" | "DNF" => if t != "" { errors.push("\{n}:7:CONFLICT") }
      "" => ()
      _ => errors.push("\{n}:6:STATUS")
    }
  }
  if !header {
    return ["1:0:HEADER"]
  }
  if rows == 0 {
    return ["0:0:NO_DATA"]
  }
  errors
}
