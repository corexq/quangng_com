# quangng — static site (Hugo)

A lightweight, git-backed static version of **quangng.com**. No PHP, no MySQL,
no Avada. Just markdown files + WebP images, built into plain HTML by [Hugo](https://gohugo.io).

## Layout
```
quangng-hugo/
├── hugo.toml            # site config
├── build.sh             # ./build.sh [--deploy|--serve]
├── content/
│   ├── blog/*.md        # 17 travel posts (markdown)
│   ├── about.md gears.md video.md
│   └── gallery/…        # 8 gallery pages (one per country + "All")
├── data/
│   ├── site.json        # name / description
│   ├── slides.json      # front-page slideshow (7 images + timing)
│   ├── countries.json   # gallery nav
│   └── gallery/*.json   # photo lists per country
├── static/
│   ├── images/webp/     # ~100 MB optimized images (the bulk of the repo)
│   ├── css/style.css
│   └── js/main.js       # slideshow + lightbox
└── layouts/             # templates (base, header, gallery, blog, …)
```
`public/` is the build output (gitignored).

## Day-to-day
```bash
./build.sh            # rebuild public/
./build.sh --serve    # live preview at http://localhost:1313 (auto-reload)
./build.sh --deploy   # rsync public/ to $DEPLOY_DEST
```

### Add a blog post
Create `content/blog/my-new-post.md`:
```markdown
---
title: My New Post
date: 2026-12-01
description: One-line summary shown on the blog list.
categories: [Nepal]
featured: /images/webp/posts/cover.webp
---
Write markdown. Drop in images:  ![](../images/webp/posts/photo.webp)
YouTube embeds work too:  <iframe src="https://www.youtube.com/embed/ID"></iframe>
```
Then `./build.sh --deploy`. That's the whole workflow — no wp-admin.

### Add a gallery photo
Drop the WebP into `static/images/webp/gallery/<country>/` and add
`{"src": "/images/webp/gallery/<country>/file.webp", "cap": "caption"}`
to `data/gallery/<country>.json`. Then `./build.sh --deploy`.

## Two ways to keep content current
1. **Author directly in git** (recommended once migrated): edit the markdown
   above, `git commit`, `./build.sh --deploy`. Optionally pair with a browser
   editor like [Decap CMS](https://decapcms.org) or [Tina](https://tina.io) for
   a wp-admin-like UI that writes markdown to your repo.
2. **Re-sync from WordPress** (transitional): the one-off migration lives in
   `../quangng-static/build/migrate_hugo.py` — it reads the fetched WP JSON and
   regenerates `content/` + `data/` + `static/images/`. Run it, then `./build.sh`.

## Hosting
`public/` is plain static files. Point any static host at it:
- **GitHub Pages** — push this repo, enable Pages on `public/` (free).
- **Your server** — `./build.sh --deploy` rsyncs to nginx (what quangng.com uses).
- **Cloudflare Pages / Netlify** — connect the repo, build command `hugo`, output `public/`.

## Size
~100 MB, almost all of it the WebP images (419 files). That's the nature of a
photo site; the HTML itself is tiny (a blog post ≈ 8 KB).
