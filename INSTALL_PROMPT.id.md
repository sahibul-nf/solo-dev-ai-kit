# Prompt instalasi — paste ke AI agent Anda

Buka **project app** di Cursor/Claude Agent mode, lalu paste blok di bawah. **Anda tidak perlu menjalankan terminal** — agent yang menjalankannya.

Sesuaikan bagian `[kurung siku]`, lalu kirim.

---

Install **solo-dev-ai-kit** ke project ini. Saya tidak menjalankan terminal — Anda jalankan semuanya.

## Sumber kit

- Clone jika belum ada: `https://github.com/sahibul-nf/solo-dev-ai-kit` → `~/solo-dev-ai-kit`
- Atau pakai path yang sudah ada: `[path/to/solo-dev-ai-kit]`

## Project ini

| Setting | Nilai |
|---------|-------|
| **Target** | workspace saat ini (app — jangan ubah repo kit) |
| **Repo GitHub** | `[owner/repo]` atau deteksi otomatis dari `git remote` |
| **Tool AI** | `[cursor,antigravity]` atau `cursor` saja |
| **Perintah tes** | `[npm test / flutter test / pytest]` |
| **Stack** | `[web / mobile / both]` (otomatis: `pubspec.yaml` → mobile) |
| **Branch** | deteksi otomatis, atau `--main-only` |

## Yang harus Anda lakukan

1. Cek prasyarat: `bash`, `git`, `python3`. Laporkan jika ada yang kurang.
2. Jalankan bootstrap dari kit:

   ```bash
   /path/to/solo-dev-ai-kit/bootstrap.sh \
     --target . \
     --repo OWNER/REPO \
     --tools cursor,antigravity \
     --ci-test "npm test"
   ```

3. **Isi** `docs/how-to-run.md` — ganti semua `TBD`; hapus bagian web atau mobile jika tidak relevan.
4. **Isi** `docs/project-guidelines.md` dengan arsitektur, konvensi, dan area yang tidak boleh disentuh (tanya saya jika ragu).
5. **Smoke test triage** — *"Login redirect loop after token refresh"*: ajukan judul dan body issue (dengan `## Acceptance criteria`). **Jangan buat issue-nya.** Tunjukkan ke saya lalu berhenti.
6. Ringkas: file yang terpasang, tool yang di-skip, dan tunjuk `docs/kit.md` + `docs/troubleshooting.md`.

Jangan implementasi fitur app. Jangan buat GitHub issue, project, atau label saat instalasi.

---

## Versi singkat

```text
Install solo-dev-ai-kit dari [path/to/solo-dev-ai-kit] ke project ini dengan
--tools cursor,antigravity --ci-test "[cmd]". Isi docs/how-to-run.md dan
docs/project-guidelines.md. Ajukan body triage issue tapi jangan buat issue-nya.
Tanpa coding fitur.
```
