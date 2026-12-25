// Public API tests derived from tests/cases.json (same fixtures as CLI tests).

///|
test "fixture 1" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,008,\"王, 球\"\"A\"\"\r\n二队\",OK,11.035\r\n100m,H,1,009,甲,DNS,\n100m,H,1,010,乙,DNF,",
    ) ==
    [],
  )
}

///|
test "fixture 2" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,\"王\n明\",OK,11.02\r\n100m,H,1,8,B,DNF,12.1",
    ) ==
    ["4:4:DUP:2", "4:7:CONFLICT"],
  )
}

///|
test "fixture 3" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,A,DNS,0",
    ) ==
    ["2:7:CONFLICT"],
  )
}

///|
test "fixture 4" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,,OK,",
    ) ==
    ["2:5:MISSING", "2:7:MISSING"],
  )
}

///|
test "fixture 5" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,OK",
    ) ==
    ["2:0:WIDTH:6"],
  )
}

///|
test "fixture 6" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,OK,0.00",
    ) ==
    ["2:7:TIME"],
  )
}

///|
test "fixture 7" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,OK,1.2345",
    ) ==
    ["2:7:TIME"],
  )
}

///|
test "fixture 8" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,\"X\"z,OK,10",
    ) ==
    ["2:5:QUOTE"],
  )
}

///|
test "fixture 9" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,a\"X,OK,10",
    ) ==
    ["2:5:QUOTE"],
  )
}

///|
test "fixture 10" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,\"Z\r",
    ) ==
    ["2:5:UNCLOSED"],
  )
}

///|
test "fixture 11" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,A,OK,10\n100m,F,1,8,A,OK,10",
    ) ==
    [],
  )
}

///|
test "fixture 12" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,A,DQ,",
    ) ==
    ["2:6:STATUS"],
  )
}

///|
test "fixture 13" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,A,OK,0.001",
    ) ==
    [],
  )
}

///|
test "fixture 14" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,,甲,OK,10",
    ) ==
    ["2:4:MISSING"],
  )
}

///|
test "fixture 15" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,OK,1,2",
    ) ==
    ["2:0:WIDTH:8"],
  )
}

///|
test "fixture 16" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,F,1,01,甲,OK,12\r100m,F,1,1,乙,DNF,",
    ) ==
    [],
  )
}

///|
test "fixture 17" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,F,1,01,甲,OK,12\r100m,F,2,01,乙,DNF,",
    ) ==
    [],
  )
}

///|
test "fixture 18" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n\"a,b\",c,1,8,张,OK,12\na,\"b,c\",1,8,乙,DNF,",
    ) ==
    [],
  )
}

///|
test "fixture 19" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,OK,10\n\n100m,H,1,8,B,OK,1e2",
    ) ==
    ["4:4:DUP:2", "4:7:TIME"],
  )
}

///|
test "fixture 20" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,OK,\n100m,H,1,8,丁,OK,10\n100m,H,1,8,张,OK,11",
    ) ==
    ["2:7:MISSING", "3:4:DUP:2", "4:4:DUP:2"],
  )
}

///|
test "fixture 21" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,\"💪\",DNS,\r\n\r\n",
    ) ==
    [],
  )
}

///|
test "fixture 22" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,OK,-1",
    ) ==
    ["2:7:TIME"],
  )
}

///|
test "fixture 23" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,OK,11.",
    ) ==
    ["2:7:TIME"],
  )
}

///|
test "fixture 24" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,OK,.5",
    ) ==
    ["2:7:TIME"],
  )
}

///|
test "fixture 25" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,OK,NaN",
    ) ==
    ["2:7:TIME"],
  )
}

///|
test "fixture 26" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,OK,10.000\n100m,H,1, 8 ,丙,DNF,  ",
    ) ==
    ["3:4:DUP:2"],
  )
}

///|
test "fixture 27" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,OK,12\r200m,H,1,8,C,OK,20",
    ) ==
    [],
  )
}

///|
test "fixture 28" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,OK,12\r100m,H,1,8,甲,DNF,",
    ) ==
    ["3:4:DUP:2"],
  )
}

///|
test "fixture 29" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,,",
    ) ==
    ["2:6:MISSING"],
  )
}

///|
test "fixture 30" {
  assert_true(
    @trackcsv.validate(
      "event,round,heat,bib,name,status,time_s\n100m,H,1,8,B,OK,14\n100m,H,1,8,\"A\r\nB\"!,OK,9",
    ) ==
    ["4:5:QUOTE"],
  )
}

///|
test "fixture 31" {
  assert_true(
    @trackcsv.validate("event,round,heat,bib,name,status,time_s\n") ==
    ["0:0:NO_DATA"],
  )
}

///|
test "fixture 32" {
  assert_true(@trackcsv.validate("") == ["1:0:HEADER"])
}

///|
test "fixture 33" {
  assert_true(
    @trackcsv.validate("round,event,heat,bib,name,status,time_s\rX,1,2,3,4,5,6") ==
    ["1:0:HEADER"],
  )
}

///|
test "fixture 34" {
  assert_true(
    @trackcsv.validate(
      "﻿event,round,heat,bib,name,status,time_s\r\n100m,F,1,7,李,OK,10.00",
    ) ==
    [],
  )
}

///|
test "fixture 35" {
  assert_true(
    @trackcsv.validate(
      "\r\n\r\nevent,round,heat,bib,name,status,time_s\r\n\"100m\",F,1,1,A,DNS,0",
    ) ==
    ["4:7:CONFLICT"],
  )
}
