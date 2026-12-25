///|
test "track csv" {
  let h = "event,round,heat,bib,name,status,time_s\r\n"
  let a = "100m,H,1,8,\"王, \"\"甲\"\"\r\n二队\",OK,11.035"
  assert_true(validate("\u{feff}" + h + a) == [])
  assert_true(
    validate(h + a + "\n100m,H,1,8,B,DNF,12.1") == ["4:4:DUP:2", "4:7:CONFLICT"],
  )
  assert_true(validate(h + a + "\r100m,F,1,8,B,DNS,") == [])
  assert_true(validate(h + "100m,F,1,8,B,DNF,") == [])
  assert_true(validate(h + "100m,F,1,8,B,DNS,0") == ["2:7:CONFLICT"])
  assert_true(validate(h + "100m,F,1,8,,OK,") == ["2:5:MISSING", "2:7:MISSING"])
  assert_true(validate(h + "100m,F,1,8,A,OK") == ["2:0:WIDTH:6"])
  assert_true(validate(h + "100m,F,1,8,A,OK,0.00") == ["2:7:TIME"])
  assert_true(validate(h + "100m,F,1,8,\"A\"x,OK,12") == ["2:5:QUOTE"])
  assert_true(validate(h + "100m,F,1,8,\"A\r") == ["2:5:UNCLOSED"])
  assert_true(validate(h) == ["0:0:NO_DATA"])
  assert_true(validate("") == ["1:0:HEADER"])
}
