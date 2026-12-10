# KURO SNS

KURO SNS の本番アプリケーションリポジトリです。

- 本番サイト: https://kurosns.cc.cd
- API: https://api.kurosns.cc.cd
- フロントエンド入口: `index.html`（`kuro-sns.html` も同じ内容に同期）
- Cloudflare Pages: `main` ブランチへの更新で自動デプロイ
- Cloudflare Worker: `kuro-sns-api`
- Supabase認証・プロフィール: `supabase/`
- Cloudflare D1マイグレーション: `cloudflare/migrations/`

Cloudflare Worker の設定は `wrangler.toml` で管理します。リポジトリのルートから `npx wrangler deploy --config wrangler.toml` でデプロイします。
