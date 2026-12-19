# کیت کمک‌های اولیه برای دوست توسعه‌دهنده / Developer First-Aid Kit

**فارسی:** این راهنمای کوتاه و عملی برای فدورای سفارشی با Kitty، Fish، Neovim با تم Kanagawa Wave، Fastfetch، tmux، Docker و ابزارهای مدرن CLI است. اگر چیزی خراب شد، اول نفس بکش؛ معمولاً مشکل یک symlink یا عضویت در گروه است، نه پایان دنیا.

**English:** This practical, no-fluff guide covers the customized Fedora setup with Kitty, Fish, Neovim (Kanagawa Wave), Fastfetch, tmux, Docker, and modern CLI tools. If something breaks, breathe first; it is usually a symlink or group membership, not the end of the world.

---

## 1. خوش‌آمدگویی و شروع سریع / Welcome & Quick Start

**فارسی:** نصب‌کننده پکیج‌های توسعه، Docker Engine و Compose و LazyGit را نصب می‌کند، Docker را فعال می‌سازد و تنظیمات را با GNU Stow به `$HOME` لینک می‌کند. تنظیمات موجود Neovim، Kitty و Fastfetch پیش از لینک شدن به پوشهٔ پشتیبان منتقل می‌شوند.

**English:** The installer adds the development packages, Docker Engine/Compose, and LazyGit; enables Docker; and links the configuration into `$HOME` with GNU Stow. Existing Neovim, Kitty, and Fastfetch configs are moved into a timestamped backup before linking.

### چک‌لیست سه‌مرحله‌ای / Three-step first-run checklist

1. **فارسی:** از حساب کاربری خارج و دوباره وارد شوید تا عضویت در گروه `docker` اعمال شود، سپس دسترسی را بررسی کنید. عضویت در این گروه عملاً معادل دسترسی root است؛ فقط به کاربران مورداعتماد بدهید.
   **English:** Log out and back in so `docker` group membership takes effect, then verify access. This group is effectively root-equivalent; grant it only to trusted users.

   ```bash
   id -nG | grep -qw docker && echo "docker group: OK"
   docker ps
   ```

2. **فارسی (اختیاری):** پوستهٔ ورود پیش‌فرض را به Fish تغییر دهید. نصب‌کننده هیچ تنظیمات سفارشی Fish را تحمیل یا مدیریت نمی‌کند؛ پوستهٔ پیش‌فرض tmux از قبل `/usr/bin/fish` است.
   **English (optional):** Switch your default login shell to Fish. The installer does not force or manage custom Fish configuration; tmux already uses `/usr/bin/fish` as its default shell.

   ```bash
   chsh -s "$(which fish)"
   ```

3. **فارسی:** GitHub CLI را احراز هویت کنید و هویت Git را تنظیم کنید. مقادیر نمونه را با نام و ایمیل خودتان جایگزین کنید.
   **English:** Authenticate GitHub CLI and set your Git identity. Replace the example values with your own name and email.

   ```bash
   gh auth login
   git config --global user.name "Your Name"
   git config --global user.email "you@example.com"
   ```

---

## 2. معرفی ابزارهای نصب‌شده / Installed Tools

**فارسی:** جدول زیر همهٔ پکیج‌ها و ابزارهای کاربری را که `install.sh` نصب می‌کند پوشش می‌دهد؛ از جمله پکیج‌های پشتیبان و اجزای Docker.

**English:** This table covers every user-facing tool and supporting package installed by `install.sh`, including the Docker components.

| Tool / package | Role — فارسی / English | Practical Backend / AI / ETL example |
| :--- | :--- | :--- |
| `fish` | پوستهٔ تعاملی و اسکریپت‌نویسی؛ این نصب‌کننده فایل تنظیمات Fish نمی‌سازد.<br>Interactive shell and scripting; no Fish config is forced. | tmux starts `/usr/bin/fish`; try `fish -c 'echo ETL ready'`. |
| `kitty` | ترمینال GPU-محور با تب و پنجره‌های قابل‌چینش.<br>GPU-accelerated terminal with tabs and tiled windows. | `kitty --directory ~/src/api` |
| `neovim` | ویرایشگر متن قابل‌توسعه برای کد و فایل‌های پیکربندی.<br>Extensible editor for code and configuration. | `nvim pipeline.py` |
| `tmux` | چندبرنامه‌سازی ترمینال؛ جلسه‌ها بعد از قطع اتصال هم باقی می‌مانند.<br>Terminal multiplexer; sessions survive disconnects. | `tmux new -s etl` |
| `fastfetch` | نمایش سریع اطلاعات سیستم، شبیه Neofetch.<br>Fast system-information display, similar to Neofetch. | `fastfetch` |
| `git` | سیستم کنترل نسخه برای کد، پیکربندی و داده‌های متنی.<br>Version control for code, config, and text data. | `git status` |
| `gh` | رابط خط فرمان GitHub برای مخزن‌ها، issue و pull request.<br>GitHub CLI for repositories, issues, and pull requests. | `gh pr list` |
| `lazygit` | رابط ترمینالی برای Git؛ از COPR رسمی `atim/lazygit` در صورت نیاز نصب می‌شود.<br>Terminal UI for Git; installed from `atim/lazygit` COPR when needed. | `cd ~/src/api && lazygit` |
| `fzf` | جست‌وجوی فازی تعاملی؛ جایگزین مناسبی برای انتخاب دستی از لیست‌های طولانی.<br>Interactive fuzzy finder for long lists. | `rg --files \| fzf` |
| `zoxide` | پرش هوشمند به پوشه‌ها؛ نسخهٔ هوشمندتر `cd` بعد از یادگیری مسیرها.<br>Smarter `cd` that learns your frequent directories. | `zoxide add ~/src/api` then `zoxide query api` |
| `ripgrep` (`rg`) | جست‌وجوی سریع متن؛ جایگزین سریع‌تر و هوشمندتر `grep`.<br>Fast text search; a quicker, smarter `grep`. | `rg -n "TODO" src` |
| `fd-find` (`fd`) | پیدا کردن فایل با دستور ساده‌تر؛ جایگزین کاربرپسند `find`.<br>Simple file finding; a friendlier `find`. | `fd -e py . src` |
| `bat` | نمایش فایل با رنگ و شمارهٔ خط؛ نسخهٔ رنگی `cat`.<br>Colored, line-numbered file display; a nicer `cat`. | `bat pipeline.py` |
| `stow` | مدیریت symlink برای نصب و به‌روزرسانی dotfiles.<br>Symlink manager for installing and refreshing dotfiles. | From the checkout: `stow --restow --target="$HOME" .` |
| `curl` | انتقال داده و فراخوانی API از خط فرمان.<br>Transfer data and call APIs from the shell. | `curl -fsS http://localhost:8000/health` |
| `unzip` | استخراج آرشیوهای ZIP برای داده یا ابزارهای ETL.<br>Extract ZIP archives containing data or tools. | `unzip dataset.zip` |
| `dnf-plugins-core` | پلاگین‌های اصلی DNF، از جمله پشتیبانی موردنیاز برای مدیریت مخزن و COPR.<br>Core DNF plugins, including repository/COPR management support. | `dnf copr list` |
| `docker-ce` + `docker-ce-cli` | موتور Docker و دستور `docker` برای ساخت و اجرای کانتینر.<br>Docker Engine and CLI for building and running containers. | `docker ps` |
| `containerd.io` | زمان‌اجرای کانتینر که Docker از آن استفاده می‌کند؛ معمولاً مستقیم مدیریت نمی‌شود.<br>Container runtime used by Docker; normally managed indirectly. | Inspect Docker with `docker info`. |
| `docker-buildx-plugin` | پلاگین Buildx برای بیلدهای مدرن و چندسکویی Docker.<br>Buildx plugin for modern and multi-platform Docker builds. | `docker buildx build -t my-api .` |
| `docker-compose-plugin` | دستور `docker compose` برای تعریف و اجرای چند سرویس.<br>Adds `docker compose` for multi-service applications. | `docker compose up -d db` |

---

## 3. پلاگین‌های Neovim / Neovim Plugins Inventory & Guide

**فارسی:** این فهرست از `.config/nvim/init.lua` استخراج شده و هر ۲۳ مخزن پلاگین را شامل bootstrapping و dependencyها می‌شود. هیچ پلاگین پنهانی اضافه نشده است.

**English:** This inventory comes from `.config/nvim/init.lua` and includes all 23 distinct plugin repositories, including the bootstrap and dependencies. No extra plugins are implied.

| Plugin repository | What it does and how to use it — فارسی / English |
| :--- | :--- |
| `folke/lazy.nvim` | **FA:** مدیر پلاگین؛ اگر موجود نباشد، شاخهٔ `stable` کلون می‌شود. با `:Lazy` مدیریت کنید یا در dashboard کلید `l` را بزنید. بررسی خودکار updates و `rocks` غیرفعال است.<br>**EN:** Plugin manager; clones the `stable` branch when missing. Manage it with `:Lazy` or dashboard key `l`. Automatic update checks and `rocks` are disabled. |
| `nvim-tree/nvim-web-devicons` | **FA:** آیکون فایل‌ها برای Lualine، Neo-tree و Telescope؛ به Nerd Font نیاز دارد.<br>**EN:** File icons for Lualine, Neo-tree, and Telescope; requires a Nerd Font. |
| `folke/noice.nvim` | **FA:** بهبود پیام‌ها، command palette، جست‌وجو و مستندات LSP با presetهای `bottom_search`، `command_palette`، `long_message_to_split` و `lsp_doc_border`.<br>**EN:** Enhances messages, command palette, search, and LSP documentation with the `bottom_search`, `command_palette`, `long_message_to_split`, and `lsp_doc_border` presets. |
| `MunifTanjim/nui.nvim` | **FA:** کتابخانهٔ رابط کاربری و dependency برای Noice و Neo-tree؛ کلید مستقیم ندارد.<br>**EN:** UI component library and dependency for Noice and Neo-tree; no direct keymap. |
| `rcarriga/nvim-notify` | **FA:** backend اعلان‌ها و dependency برای Noice.<br>**EN:** Notification backend and Noice dependency. |
| `folke/which-key.nvim` | **FA:** پس از ۵۰۰ ms پنجرهٔ راهنمای keymapها را با preset `modern` نشان می‌دهد؛ بعد از `Space` کمی صبر کنید.<br>**EN:** Shows a keymap popup after 500 ms using the `modern` preset; pause after `Space`. |
| `windwp/nvim-autopairs` | **FA:** با ورود به Insert Mode جفت‌هایی مثل `()` و `[]` را کامل می‌کند.<br>**EN:** On `InsertEnter`, automatically closes pairs such as `()` and `[]`. |
| `numToStr/Comment.nvim` | **FA:** برای toggle کردن کامنت‌ها؛ `opts = {}` است و این فایل keymap سفارشی برای آن تعریف نمی‌کند.<br>**EN:** Provides comment toggling; `opts = {}` and this file defines no custom Comment.nvim keymap. |
| `rebelot/kanagawa.nvim` | **FA:** تم `kanagawa-wave` با `transparent = false` و اولویت بارگذاری ۱۰۰۰.<br>**EN:** Loads `kanagawa-wave` with `transparent = false` and priority 1000. |
| `nvim-lualine/lualine.nvim` | **FA:** statusline با تم `kanagawa` و global status؛ mode، branch، diff، filename، diagnostics، filetype، encoding، موقعیت و پیشرفت را نشان می‌دهد.<br>**EN:** Kanagawa-themed global statusline showing mode, branch, diff, filename, diagnostics, filetype, encoding, location, and progress. |
| `nvim-neo-tree/neo-tree.nvim` | **FA:** فایل‌اکسپلورر شاخهٔ `v3.x` با Git status و diagnostics؛ با `<leader>e` باز/بسته می‌شود و داخل درخت `l`، `h` و `Y` کار می‌کنند.<br>**EN:** `v3.x` file explorer with Git status and diagnostics; toggle with `<leader>e`; use `l`, `h`, and `Y` inside the tree. |
| `nvim-lua/plenary.nvim` | **FA:** کتابخانهٔ توابع Lua و dependency برای Neo-tree و Telescope؛ تعامل مستقیم ندارد.<br>**EN:** Lua utility library and dependency for Neo-tree and Telescope; no direct interaction. |
| `nvim-telescope/telescope.nvim` | **FA:** fuzzy finder برای فایل، متن، buffer، help و فایل‌های اخیر؛ کلیدهای `<leader>f…` و داخل prompt، `C-j`/`C-k` را دارد.<br>**EN:** Fuzzy finder for files, text, buffers, help, and recent files; uses `<leader>f…` maps and `C-j`/`C-k` in the prompt. |
| `lewis6991/gitsigns.nvim` | **FA:** نشانه‌ها و hunksهای Git plus blame؛ با `]c`، `[c`، `<leader>gp` و `<leader>gb` استفاده کنید.<br>**EN:** Git signs, hunk navigation/preview, and blame; use `]c`, `[c`, `<leader>gp`, and `<leader>gb`. |
| `folke/snacks.nvim` | **FA:** در این تنظیم برای dashboard فعال است؛ کلیدهای `f`، `n`، `r`، `c`، `l` و `q` اقدامات dashboard را اجرا می‌کنند.<br>**EN:** Configured here for its dashboard; `f`, `n`, `r`, `c`, `l`, and `q` run the dashboard actions listed below. |
| `nvim-treesitter/nvim-treesitter` | **FA:** highlighting ساختاری را برای filetypeهای پیکربندی‌شده با `vim.treesitter.start` آغاز می‌کند؛ keymap سفارشی ندارد.<br>**EN:** Starts structural highlighting for configured filetypes with `vim.treesitter.start`; no custom keymap. |
| `saghen/blink.cmp` | **FA:** موتور completion نسخهٔ `1.*` با preset کلید `default` و منابع LSP، path، snippets و buffer؛ مستندات بعد از ۵۰۰ ms ظاهر می‌شود.<br>**EN:** `1.*` completion engine using the `default` keymap preset and LSP, path, snippets, and buffer sources; documentation appears after 500 ms. |
| `rafamadriz/friendly-snippets` | **FA:** مجموعهٔ snippet و dependency برای `blink.cmp`؛ از منبع `snippets` تکمیل می‌شود.<br>**EN:** Snippet collection and `blink.cmp` dependency; used through the `snippets` source. |
| `neovim/nvim-lspconfig` | **FA:** پیکربندی LSP با capabilityهای Blink؛ تنظیمات `lua_ls` و فعال‌سازی صریح `djls` را دارد و keymapهای LSP را هنگام `LspAttach` می‌سازد.<br>**EN:** Configures LSP with Blink capabilities, sets up `lua_ls`, explicitly enables `djls`, and creates LSP keymaps on `LspAttach`. |
| `mason-org/mason.nvim` | **FA:** مدیر پکیج‌های LSP و ابزارها؛ با دستور `:Mason` باز می‌شود.<br>**EN:** Manager for LSP servers and tools; open it with `:Mason`. |
| `mason-org/mason-lspconfig.nvim` | **FA:** پل Mason و LSPconfig؛ نصب `lua_ls`، `pyright`، `ts_ls`، `html`، `cssls`، `jsonls` و `gopls` را تضمین می‌کند.<br>**EN:** Bridges Mason and LSPconfig; ensures `lua_ls`, `pyright`, `ts_ls`, `html`, `cssls`, `jsonls`, and `gopls` are installed. |
| `stevearc/conform.nvim` | **FA:** هنگام `BufWritePre` فرمت می‌کند (`timeout_ms = 1000` و `lsp_format = "never"`)؛ `<leader>cf` نیز بعد از اتصال LSP فرمت async اجرا می‌کند.<br>**EN:** Formats on `BufWritePre` (`timeout_ms = 1000`, `lsp_format = "never"`); after LSP attaches, `<leader>cf` also formats asynchronously. |
| `WhoIsSethDaniel/mason-tool-installer.nvim` | **FA:** نصب `stylua`، `black`، `isort`، `prettier` و `goimports` را از طریق Mason تضمین می‌کند.<br>**EN:** Uses Mason to ensure `stylua`, `black`, `isort`, `prettier`, and `goimports` are installed. |

**جزئیات مهم / Important details:**

- **FA:** Treesitter برای `lua`، `python`، `javascript`، `typescript`، `typescriptreact`، `html`، `css`، `scss`، `json`، `bash`، `fish`، `markdown`، `yaml`، `toml` و `go` فعال می‌شود. Conform برای Lua از `stylua`، برای Python به‌ترتیب از `isort` سپس `black`، برای Go از `goimports` و برای JavaScript/TypeScript/React، HTML، CSS، SCSS، JSON، YAML و Markdown از `prettier` استفاده می‌کند.
  **EN:** Treesitter starts for `lua`, `python`, `javascript`, `typescript`, `typescriptreact`, `html`, `css`, `scss`, `json`, `bash`, `fish`, `markdown`, `yaml`, `toml`, and `go`. Conform uses `stylua` for Lua, `isort` then `black` for Python, `goimports` for Go, and `prettier` for JavaScript/TypeScript/React, HTML, CSS, SCSS, JSON, YAML, and Markdown.
- **FA:** `djls` با دستور `djls serve` صریحاً فعال است اما در فهرست `ensure_installed` نیست؛ آن را جداگانه نصب کنید. `lua_ls` تنظیم شده و در نصب تضمینی Mason حضور دارد.
  **EN:** `djls` is explicitly enabled with `djls serve` but is not in `ensure_installed`; install it separately. `lua_ls` is configured and included in Mason's ensured installations.

---

## 4. راهنمای شروع و جدول شورت‌کات‌ها / Essential Guides & Shortcuts

### 4.1 ترمینال Kitty با Kanagawa Wave / Kitty Terminal

**فارسی:** فایل Kitty هیچ `map` سفارشی ندارد، بنابراین جدول زیر شورت‌کات‌های پیش‌فرض Kitty است. فونت JetBrainsMono Nerd Font Mono با اندازهٔ ۱۰ و پالت Kanagawa Wave تنظیم شده‌اند. برای فهرست رسمی، [Kitty overview](https://sw.kovidgoyal.net/kitty/overview/) را ببینید.

**English:** `kitty.conf` defines no custom `map` entries, so these are Kitty's defaults. It uses JetBrainsMono Nerd Font Mono at size 10 and the Kanagawa Wave palette. See the [official Kitty overview](https://sw.kovidgoyal.net/kitty/overview/) for the full list.

| Key | Action — فارسی / English |
| :--- | :--- |
| `Ctrl+Shift+=` | بزرگ کردن فونت / Increase font size (zoom in). |
| `Ctrl+Shift+-` | کوچک کردن فونت / Decrease font size (zoom out). |
| `Ctrl+Shift+Backspace` | بازگرداندن اندازهٔ فونت / Restore font size. |
| `Ctrl+Shift+F11` | تمام‌صفحه / Toggle fullscreen. |
| `Ctrl+Shift+T` | تب جدید / New tab. |
| `Ctrl+Shift+Q` | بستن تب جاری / Close current tab. |
| `Ctrl+Shift+Right` / `Ctrl+Shift+Left` | تب بعدی / قبلی / Next / previous tab. |
| `Ctrl+Shift+Enter` | پنجرهٔ Kitty جدید در تب؛ layout آن را مثل split می‌چیند / New Kitty window in the tab; the layout arranges it like a split. |
| `Ctrl+Shift+W` | بستن پنجرهٔ Kitty جاری / Close current Kitty window. |
| `Ctrl+Shift+]` / `Ctrl+Shift+[` | پنجرهٔ بعدی / قبلی / Next / previous Kitty window. |
| `Ctrl+Shift+L` | تغییر layout پنجره‌ها / Cycle window layout. |
| `Ctrl+Shift+R` | شروع تغییر اندازهٔ پنجره / Start resizing the window. |
| `Ctrl+Shift+C` | کپی در clipboard / Copy to clipboard. |
| `Ctrl+Shift+V` | چسباندن از clipboard / Paste from clipboard. |
| `Ctrl+Shift+S` | چسباندن از primary selection / Paste from selection. |

**چسباندن امن چندخطی / Safe multiline paste:**

**فارسی:** تنظیم `paste_actions confirm-if-large` برای چسباندن **بزرگ** تأیید می‌خواهد، نه لزوماً برای هر paste چندخطی. قبل از Enter دستورها را بخوانید؛ اگر شک دارید اول در Neovim بچسبانید و بررسی کنید.

**English:** `paste_actions confirm-if-large` confirms **large** pastes, not necessarily every multiline paste. Read the commands before pressing Enter; when in doubt, paste into Neovim first and inspect them.

**SSH tip — فارسی / English:** برای نصب terminfo و کاهش مشکلات ترمینال روی میزبان.remote از Kitty's SSH kitten استفاده کنید. / Use Kitty's SSH kitten to help install terminfo and reduce remote terminal problems.

```bash
kitty +kitten ssh user@host
```

### 4.2 Neovim — کلیدها دقیقاً از `init.lua` / Keys taken exactly from `init.lua`

**فارسی:** هم `mapleader` و هم `maplocalleader` برابر `Space` هستند. در جدول‌ها `n` یعنی Normal، `v` یعنی Visual/Select و `x` یعنی فقط Visual؛ `C-` همان `Ctrl` است.

**English:** Both `mapleader` and `maplocalleader` are `Space`. In the tables, `n` means Normal, `v` means Visual/Select, and `x` means Visual only; `C-` means `Ctrl`.

#### عمومی، پنجره و ویرایش / General, windows, and editing

| Mode | Key | Action — فارسی / English |
| :--- | :--- | :--- |
| `n` | `<leader>w` | اجرای `<cmd>write<cr>` / Save with `<cmd>write<cr>`. |
| `n` | `<leader>q` | اجرای `<cmd>confirm quit<cr>` / Quit with `<cmd>confirm quit<cr>`. |
| `n` | `<leader>h` | اجرای `<cmd>nohlsearch<cr>` / Clear search highlighting. |
| `n` | `<Esc>` | اجرای `<cmd>nohlsearch<cr>` / Clear search highlighting. |
| `n` | `<C-h>` | اجرای `<C-w>h` / Focus window left. |
| `n` | `<C-j>` | اجرای `<C-w>j` / Focus window below. |
| `n` | `<C-k>` | اجرای `<C-w>k` / Focus window above. |
| `n` | `<C-l>` | اجرای `<C-w>l` / Focus window right. |
| `v` | `J` | اجرای `:m '>+1<CR>gv=gv` / Move down, reselect, and reindent. |
| `v` | `K` | اجرای `:m '<-2<CR>gv=gv` / Move up, reselect, and reindent. |
| `n` | `<C-d>` | اجرای `<C-d>zz` / Scroll down and center. |
| `n` | `<C-u>` | اجرای `<C-u>zz` / Scroll up and center. |
| `n` | `n` | اجرای `nzzzv` / Next search result, centered, with folds opened. |
| `n` | `N` | اجرای `Nzzzv` / Previous search result, centered, with folds opened. |
| `x` | `<leader>p` | اجرای `"_dP` / Paste without yanking; delete selection into the black-hole register first. |

#### Telescope

| Mode | Key | Action — فارسی / English |
| :--- | :--- | :--- |
| `n` | `<leader>ff` | `Telescope find_files` / پیدا کردن فایل‌ها. |
| `n` | `<leader>fg` | `Telescope live_grep` / جست‌وجوی زندهٔ متن. |
| `n` | `<leader>fb` | `Telescope buffers` / پیدا کردن bufferها. |
| `n` | `<leader>fh` | `Telescope help_tags` / جست‌وجوی برچسب‌های help. |
| `n` | `<leader>fr` | `Telescope oldfiles` / فایل‌های اخیر. |
| `n` | `<leader>f/` | `Telescope current_buffer_fuzzy_find` / جست‌وجوی فازی در فایل جاری. |
| `i` (Telescope prompt) | `<C-j>` | `move_selection_next` / انتخاب بعدی. |
| `i` (Telescope prompt) | `<C-k>` | `move_selection_previous` / انتخاب قبلی. |

**FA:** کلیدهای `<leader>ff` تا `<leader>fr` هم به‌صورت عمومی و هم در `keys` مربوط به Telescope تعریف شده‌اند؛ `<leader>f/` فقط map عمومی است.

**EN:** `<leader>ff` through `<leader>fr` are defined both globally and in Telescope's `keys`; `<leader>f/` is only a global map.

#### Neo-tree

| Mode / context | Key | Action — فارسی / English |
| :--- | :--- | :--- |
| `n` | `<leader>e` | اجرای `Neotree toggle`؛ این map هم عمومی و هم در spec پلاگین تعریف شده است / Toggle Neo-tree; defined globally and in the plugin spec. |
| Neo-tree window | `l` | `open` / باز کردن گره یا فایل. |
| Neo-tree window | `h` | `close_node` / بستن گره. |
| Neo-tree window | `Y` | کپی `node:get_id()` (مسیر گره) در register `+` / Copy the node path to the `+` clipboard register. |
| Neo-tree window | `<space>` | مقدار `none`; این کلید داخل درخت غیرفعال شده است / Set to `none`; disabled inside the tree. |

#### Git Signs

| Mode | Key | Action — فارسی / English |
| :--- | :--- | :--- |
| `n` | `]c` | `nav_hunk("next")` / hunk بعدی Git. |
| `n` | `[c` | `nav_hunk("prev")` / hunk قبلی Git. |
| `n` | `<leader>gp` | `preview_hunk()` / پیش‌نمایش hunk. |
| `n` | `<leader>gb` | `blame_line()` / Git blame برای خط جاری. |

#### LSP و Diagnostics

**فارسی:** کلیدهای LSP و `<leader>cf` فقط برای bufferای ساخته می‌شوند که رویداد `LspAttach` برای آن رخ داده باشد. کلیدهای Diagnostics عمومی هستند.

**English:** The LSP maps and `<leader>cf` are buffer-local and created only when `LspAttach` fires for that buffer. Diagnostic maps are global Normal-mode maps.

| Mode / context | Key | Action — فارسی / English |
| :--- | :--- | :--- |
| `n`, after `LspAttach` | `K` | `vim.lsp.buf.hover` / نمایش hover documentation. |
| `n`, after `LspAttach` | `gd` | `vim.lsp.buf.definition` / رفتن به definition. |
| `n`, after `LspAttach` | `gD` | `vim.lsp.buf.declaration` / رفتن به declaration. |
| `n`, after `LspAttach` | `gi` | `vim.lsp.buf.implementation` / رفتن به implementation. |
| `n`, after `LspAttach` | `gr` | `vim.lsp.buf.references` / نمایش references. |
| `n`, after `LspAttach` | `gy` | `vim.lsp.buf.type_definition` / رفتن به type definition. |
| `n`, after `LspAttach` | `<leader>lr` | `vim.lsp.buf.rename` / تغییر نام symbol. |
| `n`, after `LspAttach` | `<leader>la` | `vim.lsp.buf.code_action` / نمایش code actionها. |
| `n`, after `LspAttach` | `<leader>cf` | فرمت async با Conform و `lsp_format = "never"` / Format asynchronously with Conform, never via LSP. |
| `n` | `<leader>xx` | `vim.diagnostic.setqflist` / ارسال diagnostics به quickfix list. |
| `n` | `<leader>xd` | `vim.diagnostic.open_float` / نمایش diagnostics خط در پنجرهٔ شناور. |
| `n` | `[d` | `vim.diagnostic.goto_prev` / diagnostic قبلی. |
| `n` | `]d` | `vim.diagnostic.goto_next` / diagnostic بعدی. |

#### Snacks dashboard

| Context | Key | Exact configured action — فارسی / English |
| :--- | :--- | :--- |
| Dashboard | `f` | `:Telescope find_files` / پیدا کردن فایل. |
| Dashboard | `n` | `:ene \| startinsert` / فایل جدید و ورود به Insert Mode. |
| Dashboard | `r` | `:Telescope oldfiles` / فایل‌های اخیر. |
| Dashboard | `c` | `:e ~/.config/nvim/init.lua` / باز کردن تنظیمات Neovim. |
| Dashboard | `l` | `:Lazy` / باز کردن مدیر پلاگین. |
| Dashboard | `q` | `:qa` / خروج از همهٔ windowها. |

**FA:** Blink از preset کلید `default` استفاده می‌کند و Comment.nvim تنظیمات خالی دارد؛ برای آن‌ها keymap سفارشی در `init.lua` وجود ندارد، بنابراین اینجا کلید ساختگی ذکر نشده است.

**EN:** Blink uses its `default` keymap preset and Comment.nvim has empty opts; `init.lua` defines no custom maps for them, so no invented shortcuts are listed here.

### 4.3 tmux — bindingهای موجود در `tmux.conf` / Bindings from `tmux.conf`

**فارسی:** پیشوند (Prefix) برابر `Ctrl+Space` است، نه `Ctrl+B`. در جدول، «Prefix سپس …» یعنی اول `Ctrl+Space` را رها کنید و بعد کلید بعدی را بزنید. پوستهٔ پیش‌فرض Fish، ماوس فعال، status bar بالا و شمارهٔ window/pane از ۱ شروع می‌شود.

**English:** The prefix is `Ctrl+Space`, not `Ctrl+B`. “Prefix, then …” means press and release `Ctrl+Space`, then press the next key. Fish is the default shell, mouse support is on, the status bar is at the top, and window/pane numbering starts at 1.

| Keys | Action — فارسی / English |
| :--- | :--- |
| `Prefix`, then `C-Space` | ارسال خود Prefix به برنامهٔ جاری / Send the prefix key to the active program. |
| `Prefix`, then `r` | بارگذاری مجدد `~/.config/tmux/tmux.conf` / Reload the tmux config. |
| `Prefix`, then `h` / `j` / `k` / `l` | انتخاب pane چپ / پایین / بالا / راست / Select pane left / down / up / right. |
| `Prefix`, then `"` | تقسیم عمودی (بالا/پایین) در مسیر جاری / Vertical split (top/bottom) in the current path. |
| `Prefix`, then `%` | تقسیم افقی (چپ/راست) در مسیر جاری / Horizontal split (left/right) in the current path. |
| `Prefix`, then `c` | window جدید در مسیر جاری / New window in the current path. |
| `Shift+Left` / `Shift+Right` | بدون Prefix: window قبلی / بعدی / Without prefix: previous / next window. |
| `M-H` / `M-L` | بدون Prefix: window قبلی / بعدی؛ `M` یعنی Alt و حروف بزرگ هستند / Without prefix: previous / next window; `M` is Alt and the letters are uppercase. |
| `Prefix`, then `[` | ورود به copy mode با binding استاندارد tmux؛ این ورودی در فایل بازتعریف نشده است / Enter copy mode using tmux's standard default; this entry map is not redefined in the file. |
| In `copy-mode-vi`: `v` | شروع selection / Begin selection. |
| In `copy-mode-vi`: `C-v` | تغییر وضعیت selection مستطیلی / Toggle rectangle selection. |
| In `copy-mode-vi`: `y` | کپی selection و خروج از copy mode / Copy selection and cancel. |

```bash
tmux new -s api
tmux ls
tmux attach -t api
```

**FA:** فایل tmux در انتها TPM را از `~/.config/tmux/plugins/tpm/tpm` اجرا می‌کند. نصب‌کننده TPM یا پلاگین‌های tmux را نصب نمی‌کند؛ bindingها و تم فراهم‌شده توسط پلاگین تا نصب جداگانهٔ آن‌ها در دسترس نیستند.

**EN:** The tmux file runs TPM from `~/.config/tmux/plugins/tpm/tpm` at the end. The installer does not install TPM or tmux plugins, so plugin-provided bindings and themes require a separate TPM setup.

### 4.4 ابزارهای قدرتمند CLI / CLI Power Tools

| Command | Action — فارسی / English |
| :--- | :--- |
| `rg -n "error" src` | جست‌وجوی `error` با شمارهٔ خط در `src` / Search `src` for `error` with line numbers. |
| `rg --files -g "*.py"` | فهرست فایل‌های Python که ripgrep می‌بیند / List Python files visible to ripgrep. |
| `fzf` | انتخاب فازی از ورودی استاندارد / Fuzzy-select from standard input. |
| `rg --files \| fzf` | پیدا کردن فازی میان فایل‌ها / Fuzzy-find among files. |
| `fd -e py . src` | پیدا کردن فایل‌های `.py` زیر `src` / Find `.py` files beneath `src`. |
| `fd "test" .` | پیدا کردن نام‌هایی شامل `test` / Find names containing `test`. |
| `bat pipeline.py` | نمایش رنگی فایل / Display a file with syntax colors. |
| `bat --style=numbers,changes pipeline.py` | نمایش شمارهٔ خط و تغییرات Git / Show line numbers and Git changes. |
| `zoxide add ~/src/api` | افزودن مسیر به پایگاه‌دادهٔ zoxide / Add a path to zoxide's database. |
| `zoxide query api` | جست‌وجوی بهترین مسیر مطابق `api` / Query the best path matching `api`. |
| `zoxide init fish \| source` سپس `z api` | فعال‌سازی zoxide فقط برای جلسهٔ Fish جاری و پرش به مسیر / Enable zoxide for the current Fish session, then jump. |

**FA:** برای ماندگار کردن `z`، خودتان `zoxide init fish` را به تنظیمات Fish خود اضافه کنید؛ این مخزن عمداً هیچ فایل Fish نمی‌سازد. پکیج Fedora با نام `fd-find` دستور `fd` را فراهم می‌کند.

**EN:** To make `z` persistent, add `zoxide init fish` to your own Fish configuration; this repository deliberately creates no Fish config. Fedora's `fd-find` package provides the `fd` command.

### 4.5 Docker و Docker Compose

**فارسی:** بعد از اضافه شدن به گروه `docker` یک‌بار logout/login کنید. این گروه root-equivalent است؛ راحت اما قدرتمند، مثل قهوهٔ خیلی غلیظ.

**English:** Log out and back in after being added to the `docker` group. It is root-equivalent: convenient, powerful, and like very strong coffee.

| Command | Action — فارسی / English |
| :--- | :--- |
| `docker ps` | فهرست کانتینرهای در حال اجرا / List running containers. |
| `docker images` | فهرست imageهای محلی / List local images. |
| `docker logs -f <container>` | دنبال کردن لاگ‌ها / Follow container logs. |
| `docker exec -it <container> bash` | باز کردن shell تعاملی داخل کانتینر / Open an interactive shell in a container. |
| `docker buildx build -t my-api .` | ساخت image با Buildx / Build an image with Buildx. |
| `docker compose up -d` | ساخت و اجرای سرویس‌ها در پس‌زمینه / Create and start services in the background. |
| `docker compose ps` | وضعیت سرویس‌های Compose / Show Compose service status. |
| `docker compose logs -f <service>` | دنبال کردن لاگ یک سرویس / Follow one service's logs. |
| `docker compose down` | توقف و حذف containerها و network پروژه / Stop and remove the project's containers and network. |

**نکتهٔ SELinux در Fedora / Fedora SELinux tip:**

**FA:** برای bind mount روی فدورای با SELinux فعال ممکن است به `:z` یا `:Z` نیاز باشد. `:z` محتوا را برای اشتراک بین کانتینرها برچسب‌گذاری می‌کند؛ `:Z` برچسب خصوصی و غیرمشترک می‌سازد. این کار برچسب فایل‌های میزبان را تغییر می‌دهد؛ دامنهٔ اشتراک را آگاهانه انتخاب کنید و SELinux را غیرفعال نکنید.

**EN:** On SELinux-enforcing Fedora, bind mounts may need `:z` or `:Z`. Lowercase `:z` labels content for sharing between containers; uppercase `:Z` gives it a private, unshared label. This relabels host files, so choose the sharing scope deliberately and do not disable SELinux.

```bash
docker run --rm -v "$PWD/data:/var/lib/postgresql/data:Z" postgres:16
```

```yaml
services:
  db:
    image: postgres:16
    volumes:
      - ./data:/var/lib/postgresql/data:Z
```

### 4.6 Fastfetch

**FA:** برای دیدن اطلاعات سیستم اجرا کنید. طرح این مخزن در `~/.config/fastfetch/config.jsonc` است و پس از Stow همان فایل لینک‌شده را ویرایش می‌کنید.

**EN:** Run it for a system summary. This checkout's layout is `~/.config/fastfetch/config.jsonc`; after Stow, edit that linked file and rerun Fastfetch.

```bash
fastfetch
fastfetch --config ~/.config/fastfetch/config.jsonc
```

### 4.7 LazyGit

**FA:** داخل یک مخزن Git اجرا کنید. bindingها وابسته به پنل و نسخه هستند؛ `?` منوی keybindingهای فعال را نشان می‌دهد.

**EN:** Run it inside a Git repository. Bindings depend on panel and version; `?` opens the active keybinding menu.

```bash
cd ~/src/my-repo
lazygit
```

| Key | Action (EN / FA) |
| :--- | :--- |
| `Tab` | Switch between panels and reach Branches. / جابه‌جایی بین پنل‌ها و رفتن به Branches. |
| `Space` | In Files, stage/unstage the selected file or hunk; in Branches, checkout. / در Files استیج و آن‌استیج فایل یا hunk؛ در Branches عملیات checkout. |
| `n` | In Branches, create a new branch. / در Branches یک branch جدید می‌سازد. |
| `a` | In Files, stage/unstage all files. / در Files همهٔ فایل‌ها را استیج یا آن‌استیج می‌کند. |
| `c` | In Files, commit staged changes. / در Files تغییرات استیج‌شده را کامیت می‌کند. |
| `P` | Push the current branch to its remote/upstream. / برنچ جاری را به remote/upstream پوش می‌کند. |
| `p` | Pull from the remote for the current branch. / برای برنچ جاری از remote پول می‌گیرد. |
| `Enter` | Enter the selected panel/item; in Files, inspect files, hunks, or lines. / ورود به پنل یا مورد انتخاب‌شده؛ در Files بررسی فایل، hunk یا خطوط. |
| `b` | Context-dependent: bisect options in Commits, **not** a Branches menu. / وابسته به پنل: گزینه‌های bisect در Commits، **نه** منوی Branches. |
| `?` | Open help and the active keybindings menu. / باز کردن راهنما و منوی keybindingهای فعال. |
| `q` | Quit LazyGit. / خروج از LazyGit. |

---

## 5. چیت‌شیت اضطراری / Emergency Cheat Sheet

**FA:** وقتی همه‌چیز روی هوا رفت، از این دکمه‌های کمک‌های اولیه استفاده کن. قبل از restore یا حذف، از مسیرها و symlinkها مطمئن شو.

**EN:** When everything is on fire, use these first-aid controls. Verify paths and symlinks before restoring or deleting anything.

| Emergency | Command or path | فعل / Action — FA / EN |
| :--- | :--- | :--- |
| Neovim is stuck | `:q!` | خروج بدون ذخیره / Quit without saving. |
| Save and leave Neovim | `:wq` | ذخیره و خروج / Write and quit. |
| SSH from Kitty | `kitty +kitten ssh user@host` | استفاده از SSH kitten برای terminfo / Use the SSH kitten for terminfo help. |
| Remote terminal looks wrong | `TERM=xterm-256color ssh user@host` | fallback با `xterm-256color`؛ تنظیم جاری Kitty نیز `term xterm-256color` است / Fall back to `xterm-256color`; Kitty is also configured with `term xterm-256color`. |
| Neovim config | `~/.config/nvim/init.lua` | فایل اصلی و standalone / Main standalone config. |
| Kitty config | `~/.config/kitty/kitty.conf` | فونت، پالت و paste confirmation / Font, palette, and paste confirmation. |
| Fastfetch config | `~/.config/fastfetch/config.jsonc` | ماژول‌ها و طرح نمایش / Modules and display layout. |
| tmux config | `~/.config/tmux/tmux.conf` | Prefix، paneها و Fish / Prefix, panes, and Fish. |
| Find installer backups | `ls -ld ~/.dotfiles_backup_*` | فهرست پشتیبان‌های timestamped / List timestamped backups. |
| Refresh Stow links | `cd ~/dotfiles && stow --restow --target="$HOME" .` | بازسازی لینک‌ها از checkout / Rebuild links from the checkout. |
| Check Docker group | `id -nG` | اگر `docker` نیست، logout/login کنید / If `docker` is absent, log out and back in. |

**FA:** نصب‌کننده فقط تنظیمات موجود Neovim، Kitty و Fastfetch را به `~/.dotfiles_backup_*` منتقل می‌کند. برای restore ابتدا محتوا را مقایسه کنید؛ کورکورانه روی symlinkهای فعال کپی نکنید. این راهنما و فایل‌های نصب‌کننده عمداً توسط Stow به `$HOME` لینک نمی‌شوند. هیچ تنظیمات Fish هم ساخته یا مدیریت نمی‌شود.

**EN:** The installer moves only existing Neovim, Kitty, and Fastfetch configs into `~/.dotfiles_backup_*`. Compare content before restoring; do not blindly copy over active symlinks. This guide and the installer files are deliberately not linked into `$HOME` by Stow. No Fish configuration is created or managed.

---

**FA:** منبع حقیقت برای کلیدهای Neovim و tmux همان فایل‌های تنظیمات این مخزن است؛ برای Kitty از defaultهای رسمی و برای LazyGit از منوی `?` نسخهٔ نصب‌شده استفاده کن.

**EN:** The source of truth for Neovim and tmux keys is this checkout's config; use official Kitty defaults and your installed LazyGit's `?` menu for those tools.
