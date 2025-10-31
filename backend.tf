# S3バックエンドの設定
# 注意: 最初に手動でS3バケットを作成する必要があります
#
# 初回セットアップ手順:
# 1. AWSコンソールまたはCLIでS3バケットを作成
#    例: aws s3 mb s3://go-echo-sample-terraform-state --region ap-northeast-1
# 2. backend.tfのバケット名を実際の名前に変更
# 3. terraform init を実行

terraform {
  backend "s3" {
    # TODO: 実際のバケット名に変更してください
    bucket = "go-echo-sample-terraform-state"

    # stateファイルのキー（パス）
    key = "terraform.tfstate"

    # リージョン
    region = "ap-northeast-1"

    # 暗号化を有効化
    encrypt = true
  }
}
