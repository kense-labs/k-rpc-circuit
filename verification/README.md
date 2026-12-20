# 有限域契约验证

- 实现提交 `ffd3d466788ec9441b40de8f300d97e9d8927e95`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为三态熔断器（CLOSED/OPEN/HALF_OPEN）：连续失败触发熔断、冷却期满进入半开探测及探测成功恢复闭合。
- [独立判据及枚举](model.k) 生成 30 个观察值，期望为真的有 16 个，为假的有 14 个。
- 输入边界为闭合/熔断/半开三态、冷却时刻边界、半开并发探测上限与记录成功/失败迁移。
- 契约文件 SHA-256 为 `4855793a47139991bf0fd2d467f4490dac51cc7a110eff17ff414ab65403da40`。

## 结果

```text
states: 59 generated, 30 distinct, 0 left on queue, depth 2
actions (times enabled): Done=29 Evaluate=29
VERDICT: PASS
states: 61 generated, 31 distinct, 0 left on queue, depth 2
actions (times enabled): Done=30 Evaluate=30
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `now_ms >= cb.open_until_ms` 改为 `now_ms > cb.open_until_ms` 后，第 16 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
