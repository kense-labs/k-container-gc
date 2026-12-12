# 有限域契约验证

- 实现提交 `3aafefbceaa822674ab33f5f177beea49ffbc741`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按调用方提供的稳定清单、引用边和根集合生成未引用内容候选及字节总数。保留从活动根、固定项、未过期租约和宽限期内内容可达的全部依赖。拒绝重复摘要、无效索引、异常时钟或合计溢出。最多 4096 个对象和 32768 条边。结果是候选集合，不执行删除，调用方须保证清单完整且在执行前重新确认引用。
- [独立判据及枚举](model.k) 生成 1536 个观察值，期望为真的有 1024 个，为假的有 512 个。
- 输入边界为三个对象之间的 64 种有向边组合、八种根集合以及三个时钟或输入状态，用传递闭包独立核对候选与总量。另测共享层、环、固定项、重复摘要和溢出。未验证并发清单变化、真实宿主内容存储和磁盘回收。
- 契约文件 SHA-256 为 `e56d69c5d97a5cca31a552dfc845a010b6610495ea5935afdcae6b49a14bac48`。

## 结果

```text
states: 3071 generated, 1536 distinct, 0 left on queue, depth 2
actions (times enabled): Done=1535 Evaluate=1535
VERDICT: PASS
states: 3073 generated, 1537 distinct, 0 left on queue, depth 2
actions (times enabled): Done=1536 Evaluate=1536
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `item.lease_until > now` 改为 `item.lease_until >= now` 后，第 0 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
