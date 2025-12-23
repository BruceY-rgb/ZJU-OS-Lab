# 浙江大学 2025 年操作系统实验

本仓库是浙江大学 2025 年秋季学期**操作系统**课程的教学仓库，包含所有实验文档和代码。

## 项目简介

本课程实验旨在通过一系列递进式的实验任务，带领学生从零开始构建一个基于 RISC-V 64 位架构的简易操作系统内核，深入理解操作系统的核心概念和实现机制。

### 技术栈

- **架构**: RISC-V 64 位 (RV64)
- **模拟器**: QEMU 8.2.2+
- **固件**: OpenSBI
- **工具链**: RISC-V GNU Toolchain
- **调试器**: GDB
- **文档**: MkDocs Material

## 实验内容

实验按照操作系统的层次结构，由底向上逐步实现各个核心功能：

| 实验 | 主题 | 核心内容 |
|------|------|----------|
| **Lab 0** | GDB & QEMU 调试 | 熟悉 QEMU 模拟器和 GDB 调试工具 |
| **Lab 1** | 内核引导与时钟中断 | RISC-V 汇编、OpenSBI 接口、中断处理 |
| **Lab 2** | 内核线程调度 | 进程管理、调度算法实现 |
| **Lab 3** | 虚拟内存管理 | 页表机制、内存映射 |
| **Lab 4** | 用户态程序 | 用户态与内核态切换、系统调用 |
| **Lab 5** | 缺页异常与 fork | 缺页处理、进程创建机制 |
| **Lab 6** | 文件系统 | VFS 设计、FAT32 文件系统实现 |

## 项目结构

```
.
├── docs/              # 实验文档（Markdown 格式）
│   ├── lab0.md       # 各实验的详细指导文档
│   ├── lab1.md
│   ├── ...
│   ├── faq.md        # 常见问题及解答
│   ├── docker.md     # Docker 使用说明
│   └── spike.md      # Spike 模拟器使用说明
├── src/              # 实验代码
│   ├── lab0/         # 各实验的源代码和资源
│   ├── lab1/
│   └── ...
├── mkdocs.yml        # 文档构建配置
└── README.md         # 本文件
```

## 快速开始

### 环境要求

- Ubuntu 24.04 或更高版本（推荐）
- QEMU 8.2.2+
- RISC-V GNU Toolchain
- GDB (支持 RISC-V)

详细的环境配置请参考 [Lab 0 实验文档](https://zju-os-sld.pages.zjusct.io/os-25fall/lab0)。

### 查看实验文档

实验文档已部署到 GitLab Pages，可直接访问：

[https://zju-os-sld.pages.zjusct.io/os-25fall](https://zju-os-sld.pages.zjusct.io/os-25fall)

### 本地渲染文档

如需在本地查看实验文档：

```bash
# 安装依赖
pip3 install mkdocs-material

# 启动本地服务器
mkdocs serve

# 访问 http://127.0.0.1:8000/os-25fall
```

### 编译运行实验

以 Lab 1 为例：

```bash
cd src/lab1
make
make run         # 运行
make debug       # 调试模式
```

## 实验要求

- 请各位同学**独立完成**作业，任何抄袭行为都将使本次作业判为 0 分
- 在学在浙大中提交 PDF 格式的实验报告以及相应的实验资料
- 报告需包含：
  - 实验过程记录与截图
  - 每一步命令及结果的必要解释
  - 遇到的问题和解决方案
  - 心得体会
  - 思考题答案

详细的提交要求请参考 [常见问题及解答 - 实验提交要求](https://zju-os-sld.pages.zjusct.io/os-25fall/faq/#_2)。

## 学习资源

### 推荐课程

- [NJU 蒋炎炎 OS 实验](https://jyywiki.cn/OS/2025/)
- [rCore-Tutorial-Book](https://rcore-os.cn/rCore-Tutorial-Book-v3/)
- [全国大学生操作系统比赛](https://github.com/oscomp)

### 技术手册

- [RISC-V 技术手册](https://riscv.atlassian.net/wiki/spaces/HOME/pages/16154769/RISC-V+Technical+Specifications)
- [RISC-V 汇编教程](https://riscv-programming.org/)
- [GCC 编译器手册](https://gcc.gnu.org/onlinedocs/)
- [GNU Binutils 工具集](https://sourceware.org/binutils/docs/)

### Linux 使用入门

- [The Missing Semester of Your CS Education](https://missing-semester-cn.github.io/2020/shell-tools)
- [GNU/Linux Command-Line Tools Summary](https://tldp.org/LDP/GNU-Linux-Tools-Summary/html/index.html)

## 致谢

感谢以下各位老师和助教的辛勤付出！

[申文博](https://wenboshen.org/)、[周亚金](https://yajin.org/)、徐金焱、周侠、管章辉、张文龙、刘强、孙家栋、周天昱、庄阿得、王琨、沈韬立、王星宇、朱璟森、谢洵、[潘子曰](https://pan-ziyue.github.io/)、朱若凡、季高强、郭若容、杜云潇、吴逸飞、李程浩、朱家迅、王行楷、陈淦豪、赵紫宸、[王鹤翔](https://tonycrane.cc)、许昊瑞、[朱宝林](https://github.com/bowling233)、[张恒斌](https://github.com/hharryz)。

## License

本项目仅供浙江大学操作系统课程教学使用。

## 联系方式

- 课程仓库: [https://git.zju.edu.cn/zju-os-sld/os-25fall](https://git.zju.edu.cn/zju-os-sld/os-25fall)
- 文档网站: [https://zju-os-sld.pages.zjusct.io/os-25fall](https://zju-os-sld.pages.zjusct.io/os-25fall)
