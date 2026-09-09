# 旅途档案（Trip Archive）

一个零依赖的纯静态多旅程站点，用于集中管理你的自驾 / 旅行计划。可直接部署到 **Vercel**（自动关联 GitHub），也支持任何静态托管。

## 目录结构

```
xingjiang-beijiang-itinerary/
├── index.html          # 站点首页：旅程卡片总览（自动读取 trips.json 渲染）
├── trips.json          # 旅程清单数据（首页据此生成卡片）
├── vercel.json         # Vercel 静态部署配置
├── assets/
│   ├── report.css      # 共享样式表（CSS 变量驱动主题，被所有旅程页复用）
│   ├── js/             # 共享 JS 库：echarts.min.js、mermaid.min.js
│   └── fonts/          # 共享字体（BricolageGrotesque）
└── trips/
    └── beijiang-2026/  # 一条旅程 = 一个独立目录
        ├── index.html  # 该旅程的页面
        └── assets/     # 该旅程专属图片 + charts.js（图表数据）
```

## 如何新增一条旅程（三步）

1. **复制一个旅程目录**：复制 `trips/beijiang-2026` 并重命名，例如 `trips/qinghai-2027`。
2. **修改页面内容**：编辑 `trips/<新目录>/index.html`
   - 替换标题、封面图（放在同目录 `assets/` 下并更新 `<img>` 的 `src`）；
   - 样式已由共享的 `../../assets/report.css` 提供，如需换配色，在页面内 `<style>` 里覆盖 `:root` 变量（见下）；
   - 图表数据写在 `assets/charts.js`（引用共享的 `echarts`），沿用现有写法即可。
3. **在根目录 `trips.json` 追加一条记录**，首页会自动生成卡片：

```json
{
  "slug": "qinghai-2027",
  "title": "青海湖环线 · 6天",
  "subtitle": "西北高原环湖自驾",
  "cover": "trips/qinghai-2027/assets/hero_2560x1440.jpg",
  "route": "西宁 · 青海湖 · 茶卡盐湖",
  "days": "6 天",
  "period": "2027.05.01 – 05.06",
  "people": "2 人自驾",
  "url": "trips/qinghai-2027/index.html"
}
```

### 换肤（可选）

每个旅程页顶部有 `<style>`，可通过 CSS 变量定制专属配色，例如：

```css
:root{
  --accent:#1f6f6e;  /* 主色 */
  --accent2:#b8552b; /* 辅色 */
  --bg:#eef5f4;      /* 页面背景 */
}
```

不改则使用默认的"北疆金秋"配色，换色不换结构。

## 本地预览

在项目根目录启动任意静态服务器，如：

```powershell
python -m http.server 8900
# 打开 http://localhost:8900/ 即可
```

> 直接用浏览器双击 `index.html` 也能看（首页已内置兜底数据），但建议用本地服务器以完整走通 `trips.json` 的 fetch 与相对资源路径。

## 部署到 Vercel（GitHub 自动构建）

纯静态站点，Vercel 无需任何构建命令：

1. 把这个目录整个提交并推到 GitHub 仓库（保留上述目录结构，仓库根目录即可）。
2. 在 [vercel.com](https://vercel.com) 用 GitHub 登录 → **Add New Project** → 导入该仓库。
3. Framework Preset 选 **Other**（或保持自动），**Build Command** 留空，Output Directory 保持根目录。Vercel 会自动识别静态文件。
4. 点 Deploy 完成；绑定自定义域名后在根目录可加 `vercel.json` 的域配置。

之后每次 `git push`，Vercel 都会自动重新部署。

## 说明

- 全部为静态文件，无后端、无构建依赖；部署即文件上传。
- 若某个旅程删掉对应目录，记得同步删除 `trips.json` 里的记录，避免首页出现死链。