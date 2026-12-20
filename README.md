# k-rpc-circuit

K0474 · 熔断恢复 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

三态熔断器（CLOSED/OPEN/HALF_OPEN）：连续失败触发熔断、冷却期满进入半开探测及探测成功恢复闭合。

## 架构与安装

根门面 [`rpc_circuit.k`](rpc_circuit.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import rpc_circuit;`：

```sh
k add kense-labs/k-rpc-circuit --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](rpc_circuit.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：闭合/熔断/半开三态、冷却时刻边界、半开并发探测上限与记录成功/失败迁移。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
