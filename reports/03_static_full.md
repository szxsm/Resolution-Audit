# 全量词法扫描（原始源码）

时间：2026-12-07T21:55:00+00:00（UTC）
范围：`source/Resolution` 下全部 38,409 个 `.lean` 文件。

## 方法

`tools/static_scan_full.py`：

- 逐文件读取；
- 去掉嵌套块注释 `/- ... -/`、行注释 `--` 和字符串字面量；
- 对剩余代码做整词匹配：

```text
sorry, admit, sorryAx, axiom, unsafe, native_decide,
bv_decide, Lean.trustCompiler, addDecl, modifyEnv
```

这不是证明搜索；只是发现直接写在源码里的可疑关键字。宏、tactic、生成的声明、
依赖库中的关键字不会被此扫描覆盖。

## 结果

```text
files_scanned = 38,409
hits_total = 0
tokens = {}
```

即：在去掉注释和字符串后，原始 `source/Resolution` 中没有出现上述 10 个词法标记。

输出：`audit/static_full.json`。

## 解释与限制

- 这支持“原始项目源码没有直接写 `sorry`/`axiom`/`unsafe` 等”的判断。
- 不能据此证明编译后的声明不依赖 `sorryAx`：依赖库、宏生成、环境扩展仍可能引入。
- 实际的传递公理检查由 `#print axioms` 完成；已检查的 56 个声明均只含标准三公理。
- 依赖源码不在本扫描范围；例如 `source/dependencies/batteries/Batteries/Classes/RatCast.lean`
  有 `sorry` 警告，但未出现在已检查目标的公理依赖中。
- 关键字扫描也不能替代数学语义审查。

## 结论

原始项目源码层面未发现直接的可疑关键字；结合 56 个声明的公理检查，当前没有证据表明
已检查目标依赖 `sorryAx` 或额外公理。全项目仍未做逐声明公理检查。
