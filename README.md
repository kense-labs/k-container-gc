# k-container-gc

K0980 · 未引用层回收规划 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按调用方提供的稳定清单、引用边和根集合生成未引用内容候选及字节总数。保留从活动根、固定项、未过期租约和宽限期内内容可达的全部依赖。拒绝重复摘要、无效索引、异常时钟或合计溢出。最多 4096 个对象和 32768 条边。结果是候选集合，不执行删除，调用方须保证清单完整且在执行前重新确认引用。

## 使用与验证

在消费项目运行 `k add kense-labs/k-container-gc` 和 `k lock`，然后在源码中使用 `import container_gc;`。

[实现](container_gc.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

三个对象之间的 64 种有向边组合、八种根集合以及三个时钟或输入状态，用传递闭包独立核对候选与总量。另测共享层、环、固定项、重复摘要和溢出。未验证并发清单变化、真实宿主内容存储和磁盘回收。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
