# 个人学术主页

这是一个基于 [luost26/academic-homepage](https://github.com/luost26/academic-homepage) 的 Jekyll 学术主页，已完成中文化、示例数据清理和基础视觉优化，可直接部署到 GitHub Pages。

## 先完成这 5 项

1. 编辑 `_data/profile.yml`，填写姓名、职位、单位、邮箱和学术主页链接。
2. 用个人照片替换 `assets/images/photos/avatar-placeholder.svg`，并同步修改 `portrait_url`。
3. 按需填写 `education`、`experience`、`awards`。三张独立卡片分别由 `_data/display.yml`
   中的 `show_education`、`show_experience`、`show_awards` 控制。
4. 在 `_news/` 和 `_publications/` 添加动态与论文；有内容后打开对应首页开关。
5. 将仓库命名为 `<你的 GitHub 用户名>.github.io`，在仓库 Settings → Pages 中启用 GitHub Pages。

## 中英文切换

导航栏右侧提供中英文切换按钮，选择结果会保存在浏览器中，刷新或打开其他页面后仍会沿用。

双语内容遵循“中文字段 + `_en` 英文字段”的规则。例如：

```yaml
positions:
- name: "博士研究生"
  name_en: "Ph.D. Student"
```

个人简介使用 `short_bio` 与 `short_bio_en`；研究方向、教育经历、学术动态和论文也可以分别添加
`name_en`、`description_en`、`title_en`、`abstract_en` 等字段。没有填写英文版本时，页面会自动沿用中文内容。


当前仓库是从模板克隆得到的，首次发布前请把远程地址切换到你自己的仓库：

```bash
git remote rename origin upstream
git remote add origin https://github.com/<你的 GitHub 用户名>/<你的 GitHub 用户名>.github.io.git
git push -u origin main
```

## 添加学术动态

在 `_news/` 中新建 Markdown 文件：

```yaml
---
title: "论文被 <strong>会议名称</strong> 接收"
date: 2026-07-31 10:00:00 +0800
---
```

## 添加论文

在 `_publications/年份/` 中新建 Markdown 文件：

```yaml
---
title: "论文标题"
date: 2026-07-31 00:00:00 +0800
selected: true
pub: "会议或期刊名称"
pub_date: "2026"
abstract: "用一到两句话概括论文贡献。"
authors:
  - 你的姓名
  - 合作者姓名
links:
  Paper: https://example.com/paper.pdf
  Code: https://github.com/your-id/your-repo
---
```

如需给合作者姓名添加链接，在 `_data/authors.yml` 中补充：

```yaml
"合作者姓名":
  url: https://example.com
```

## 本地安装与预览

项目需要 Ruby 3.2–3.4。首次运行：

```bash
bundle install
bundle exec jekyll serve
```

浏览器打开 `http://127.0.0.1:4000/`。

Windows PowerShell 也可以使用项目脚本：

```powershell
.\scripts\jekyll.ps1 install
.\scripts\jekyll.ps1 serve
```

执行完整生产构建：

```powershell
.\scripts\jekyll.ps1 build
```

## 目录说明

- `_data/profile.yml`：个人信息、研究方向、教育和工作经历
- `_data/display.yml`：首页模块开关
- `_data/navigation.yml`：导航栏
- `_news/`：学术动态
- `_publications/`：论文
- `_showcase/`：Showcase 展示条目；页面开关为 `_data/display.yml` 中的 `showcase.enabled`
- `assets/images/`：头像、机构标识和论文封面
- `_config.yml`：Jekyll 与站点配置

## GitHub Pages 自动部署

项目已包含 `.github/workflows/pages.yml`。推送到 `main` 分支后，在仓库 Settings → Pages → Build and deployment 中选择 **GitHub Actions**，工作流会自动构建并发布 `_site`。

如果主页仓库名为 `<username>.github.io`，保持 `_config.yml` 中 `baseurl: ""`。如果部署到普通项目仓库，例如 `<username>.github.io/academic_page/`，将其改为 `baseurl: "/academic_page"`。

模板采用 MIT License，页脚保留了原模板链接。
