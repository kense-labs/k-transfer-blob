# k-transfer-blob

K0517 · 统一对象接口 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

统一对象存储 URI 解析与打开校验（s3://, gs://, mem://）：验证协议白名单、桶名规则、键路径防越界及只读保护。

## 架构与安装

根门面 [`transfer_blob.k`](transfer_blob.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import transfer_blob;`：

```sh
k add kense-labs/k-transfer-blob --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](transfer_blob.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：合法与非法协议、桶名、含 .. 越界对象键及读写模式组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
