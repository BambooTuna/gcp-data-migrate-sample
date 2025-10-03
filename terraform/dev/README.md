## 初期設定
1. GCPのプロジェクトを作成する
2. Terraformのバックエンド用のGCSバケットを作成する

```bash
$ gcloud config set project webbing-474000-n6
$ gsutil mb -l asia-northeast1 -p webbing-474000-n6 gs://webbing-474000-n6-terraform
$ gsutil versioning set on gs://webbing-474000-n6-terraform
```

3. Terraformの初期化

```bash
$ terraform init
```
