# k-archive-ar

K0295 · 静态库归档 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Unix 静态库 ar (!<arch>\n) 归档成员解析器，校验 60 字节成员头、结束魔数 (`\n)、十进制大小与偶数对齐。

## 架构与安装

根门面 [`archive_ar.k`](archive_ar.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import archive_ar;`：

```sh
k add kense-labs/k-archive-ar --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](archive_ar.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖归档魔数、成员头结束魔数、奇偶成员长度对齐与截断成员共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
