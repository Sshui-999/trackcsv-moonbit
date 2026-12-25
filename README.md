# Track CSV · 田径径赛成绩校验器
当前版本：MoonBit 核心库与 JavaScript 后端 CLI。本机通过 36 个 MoonBit 测试块（其中 35 个与 CLI 共用同一组输入）和 35 个 CLI 用例。已公开 GitHub；已发布到 Mooncakes（0.1.0）；尚未确认报名或通过验收。AI 辅助生成，须由使用者审查。

## 用途

为赛后录入复核 CSV。按项目、轮次、组别与号码查重，区分有效成绩、未起跑和未完赛；只报告问题，不修改原表。

## 运行和测试

需要 MoonBit 工具链和 Node.js。本机验证环境：MoonBit 0.1.20261218、Node.js 26.15.0。以下命令在模块目录执行：

`moon run --target js cmd/main < examples/valid.csv`
`moon run --target js cmd/main < examples/issues.csv`
`moon test --target js`
`node tests/cli.test.js`

CLI 从标准输入读取 UTF-8；有效时输出 OK 并返回 0，有问题时逐行输出错误并返回 1。测试驱动使用 `~/.moon/bin/moon`，比较每个用例的输出和退出码。本机结果：35/35；不代表赛事验收。

## 库接口

核心包公开 `validate(csv : String) -> Array[String]`。在消费者的 `moon.pkg` 中导入 `"Sshui-999/trackcsv" @trackcsv`，再调用 `@trackcsv.validate(csv)`；空数组表示没有发现问题。模块名 `Sshui-999/trackcsv` 已发布到 Mooncakes，版本为 0.1.0。

>
## 输入约定

使用 UTF-8（可含一个起始 BOM），第一条非空记录必须为以下七列，顺序固定。

```csv
event,round,heat,bib,name,status,time_s
100m,H,1,008,"陈, ""小明""
一队",OK,11.43
100m,H,1,008,李雷,DNF,0
100m,H,1,009,,OK,
100m,F,1,008,陈明,DNS,
```

- 分隔符为英文逗号。允许 LF、CRLF、CR。双引号须从字段首字符开始，内部双引号写两次。引号内可以有逗号和换行。闭引号后只接受逗号、换行或文件尾。
- 跳过完全空白的物理空行。仅含空格的行按一列处理。引号内换行统一为 LF。每列解析后去除首尾空白，姓名或编号的内部字符保留。
- 前六列均必填，按文本匹配并区分大小写。项目名建议含组别，例如 女子U18-100m。相同 event、round、heat 中 bib 不得重复。008 和 8 视作不同号码。跨项目、轮次或组别可复用号码。首个具有完整查重键的七列记录保留优先，即使成绩列有误。
- OK 要求大于零的十进制秒数，必含整数部分，可有 1 至 3 位小数，例如 11.43、65、0.001。拒绝负数、指数、零和分秒格式。DNS、DNF 的 time_s 必须为空，末尾逗号不能省略。其余状态暂不支持。

## 输出说明

每条一行，格式为 `物理行:字段序号:错误码[:附加信息]`。行列从 1 起算，列 0 表示整条记录，行 0 表示整个文件。跨行记录按起始物理行定位，QUOTE 指实际出错行。

|代码|含义|
|---|---|
|HEADER|表头不匹配或文件为空|
|NO_DATA|表头后没有数据|
|WIDTH|列数不等于 7，末项为实际列数|
|QUOTE / UNCLOSED|引号位置错误或引号未闭合|
|MISSING|必填字段缺失|
|DUP|号码重复，末项是首次出现的物理行号|
|STATUS|状态不支持|
|TIME|秒数格式不合法或为零|
|CONFLICT|DNS 或 DNF 同时填写了成绩|

例如，示例中的第 2 条数据位于物理第 4 行。第 4 列号码在物理第 2 行出现过，状态 DNF 又带有数字 0，因此同一行会报两个错误。

```text
4:4:DUP:2
4:7:CONFLICT
5:5:MISSING
5:7:MISSING
```

表头错误或引号语法错误时停止，以免错位误报。列数不对时跳过该条，继续校验下一条。其他业务错误可累积。暂不做田赛、道次、风速、排名或赛事规则裁决。全文件载入内存，尚无流式处理。无效 UTF-8 或输入读取失败由 Node 抛错，不属于上述 CSV 诊断。

## 验证记录

- 本机用 MoonBit 0.1.20261218 的 JS 后端执行 `moon test`：1 个测试块通过；两个示例经 CLI 运行，问题样例与预期文件一致；35 个 CLI 用例的输出及退出码均匹配。
- 本机运行 `node tests/reference.js`：35 个固定用例和 1,972 个生成用例通过。这是独立 JavaScript 模型的结果，不代表 MoonBit 对全部生成用例均通过。
- `tests/cases.json` 保存固定输入和预期诊断；`tests/cli.test.js` 实际调用 MoonBit CLI，`tests/reference.js` 单独运行 JavaScript 参考模型。
- 在线环境和 CLI 依据见 [运行脚本](https://docs.moonbitlang.com/en/latest/toolchain/moon/script-mode.html)、[命令行](https://docs.moonbitlang.com/en/latest/toolchain/moon/commands.html)、[编写测试](https://docs.moonbitlang.com/en/latest/language/tests.html)、[JS 接口](https://docs.moonbitlang.com/en/stable/language/ffi.html)。
