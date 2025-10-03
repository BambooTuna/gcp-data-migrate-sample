```bash
$ gcloud config set project bak-pj-dev
$ gsutil mb -l asia-northeast1 -p bak-pj-dev gs://bak-pj-dev-terraform
$ gsutil versioning set on gs://bak-pj-dev-terraform
```
