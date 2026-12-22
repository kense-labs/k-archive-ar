# 有限域契约验证

- 实现提交 `77cabc641256bbbf7dade05cfd1cba5509ec6aa9`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Unix 静态库 ar (!<arch>\n) 归档成员解析器，校验 60 字节成员头、结束魔数 (`\n)、十进制大小与偶数对齐。
- [独立判据及枚举](model.k) 生成 33 个观察值，期望为真的有 5 个，为假的有 28 个。
- 输入边界为覆盖归档魔数、成员头结束魔数、奇偶成员长度对齐与截断成员共 32 组样本。
- 契约文件 SHA-256 为 `4ded32546c978a5edd51f5fa6000a086eb288d310f719b288d4968546ffec572`。

## 结果

```text
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
states: 67 generated, 34 distinct, 0 left on queue, depth 2
actions (times enabled): Done=33 Evaluate=33
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if buf[offset + 58] != 96 || buf[offset + 59] != 10 {` 改为 `if buf[offset + 58] != 96 && buf[offset + 59] != 10 {` 后，第 16 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
