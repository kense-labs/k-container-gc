# k-container-gc

K0980 · 未引用层回收规划 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按调用方提供的稳定清单、引用边和根集合生成未引用内容候选及字节总数。保留从活动根、固定项、未过期租约和宽限期内内容可达的全部依赖。拒绝重复摘要、无效索引、异常时钟或合计溢出。最多 4096 个对象和 32768 条边。结果是候选集合，不执行删除，调用方须保证清单完整且在执行前重新确认引用。

## 架构与安装

公开接口与实现位于 [`container_gc.k`](container_gc.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import container_gc;`：

```sh
k add kense-labs/k-container-gc --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](container_gc.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：三个对象之间的 64 种有向边组合、八种根集合以及三个时钟或输入状态，用传递闭包独立核对候选与总量。另测共享层、环、固定项、重复摘要和溢出。未验证并发清单变化、真实宿主内容存储和磁盘回收。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
