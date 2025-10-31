# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 概要

これは`go_echo_sample`プロジェクトのためのTerraformインフラストラクチャリポジトリです。すべてのTerraform操作はDockerコンテナ経由で実行され、ローカルにTerraformをインストールする必要がありません。

## 開発ワークフロー

### 初期セットアップ
```bash
# 1. S3バケットを作成（backend.tfで指定されたバケット）
aws s3 mb s3://go-echo-sample-terraform-state --region ap-northeast-1

# 2. backend.tfのバケット名を確認・更新

# 3. Terraformを初期化
make init
```

### 標準的なTerraform操作
すべてのTerraformコマンドは、カレントディレクトリをボリュームマウントしたDockerコンテナ内で実行されます：

```bash
make plan           # インフラの変更内容をプレビュー
make apply          # 変更を適用（確認あり）
make apply-auto     # 変更を適用（確認なし）
make destroy        # インフラを削除（確認あり）
make destroy-auto   # インフラを削除（確認なし）
```

### コード品質管理
```bash
make fmt       # すべての.tfファイルを再帰的にフォーマット
make validate  # Terraform設定の構文を検証
```

### デバッグ
```bash
make shell  # Terraformコンテナ内でインタラクティブシェルを開く
make clean  # .terraform/、ロックファイル、stateファイルを削除（注意して使用）
```

## アーキテクチャ

### インフラストラクチャ構成

このTerraformで構築されるAWSインフラストラクチャ：

**ネットワーク層 (vpc.tf)**
- VPC: 192.168.0.0/16
- パブリックサブネット × 2 (ap-northeast-1a, 1c)
- プライベートサブネット × 2 (ap-northeast-1a, 1c)
- インターネットゲートウェイ
- ルートテーブル（パブリック、プライベート）

**セキュリティ (security_groups.tf)**
- ALBセキュリティグループ:
  - インバウンド: 80 (本番), 8081 (テスト)
  - アウトバウンド: すべて許可
- ECSタスクセキュリティグループ:
  - インバウンド: ALBからのみ 8080ポート
  - アウトバウンド: すべて許可

**ロードバランサー (alb.tf)**
- Application Load Balancer (パブリックサブネット)
- Blueターゲットグループ (本番環境)
- Greenターゲットグループ (新バージョンデプロイ先)
- リスナー 80番ポート → 本番トラフィック
- リスナー 8081番ポート → テストトラフィック

**コンテナオーケストレーション (ecs.tf)**
- ECSクラスター (Fargate)
- Container Insights有効化
- ECSサービス (プライベートサブネット)
- デプロイコントローラー: CODE_DEPLOY (Blue/Greenデプロイ)
- タスク起動: Fargateキャパシティプロバイダー

**デプロイメント (codedeploy.tf)**
- CodeDeployアプリケーション
- デプロイメントグループ (Blue/Greenデプロイ設定)
- 自動ロールバック有効
- 旧環境削除までの待機時間: 5分

**タスク定義 (task_definition.tf)**
- 初期タスク定義 (nginx:alpine)
- `lifecycle.ignore_changes = all` で別リポジトリでの管理を許可
- ECSタスク実行ロール
- CloudWatch Logsグループ:
  - `/ecs/go-echo-sample-dev/nginx` (nginxログ)
  - `/ecs/go-echo-sample-dev/app` (Go Echoアプリログ)

**IAM (iam.tf)**
- CodeDeploy用サービスロール
- ECSタスク実行ロール

### デプロイメントフロー

1. **新バージョンのデプロイ**
   - 別リポジトリで新しいタスク定義を作成
   - CodeDeployが自動的にGreenターゲットグループにデプロイ

2. **テスト**
   - `http://alb-dns:8081` でGreen環境をテスト

3. **本番切り替え**
   - CodeDeployが本番リスナー(80番)をGreenに切り替え
   - トラフィックが新バージョンに流れる

4. **クリーンアップ**
   - 5分後に旧Blue環境を自動削除

5. **ロールバック**
   - デプロイ失敗時は自動的に旧バージョンに戻る

### Dockerベースの実行環境

すべてのTerraformコマンドは公式の`hashicorp/terraform:latest`イメージを使用したコンテナ内で実行されます。Makefileはボリュームマウント（`-v $(PWD):/terraform`）を使用してDockerの複雑さを抽象化し、stateファイルと設定がホスト上に保持されるようにしています。

### 関連リポジトリ

- **アプリケーションリポジトリ**: `go_echo_sample_app/` - Go Echoアプリケーションのソースコード
- **タスク定義管理**: 別リポジトリでECSタスク定義を管理（Docker imageのビルド、タスク定義の更新など）

## 重要な注意事項

### State管理
- **Stateファイル**: S3バックエンド（`backend.tf`）を使用してstateファイルを管理しています。DynamoDBによるロックは使用していないため、複数人での同時実行には注意が必要です。
- **バックエンド設定**: 初回セットアップ時にS3バケットを手動で作成する必要があります。`backend.tf`のバケット名を環境に合わせて変更してください。

### タスク定義管理
- **初期タスク定義**: このTerraformで初回のみタスク定義を作成します（nginx:alpine）
- **lifecycle設定**: `ignore_changes = all` により、初回作成後はTerraformで管理されません
- **コンテナ名の一致**: タスク定義のコンテナ名（"nginx"）とTerraformの`alb_container_name`変数を一致させる必要があります
- **別リポジトリでの管理**: タスク定義の更新は別リポジトリで行い、CodeDeployが自動的にBlue/Greenデプロイを実行します
- **ECSサービスのlifecycle**: `task_definition`と`load_balancer`への変更を無視し、CodeDeployによる管理を許可しています

### ネットワーク構成
- **パブリックサブネット配置**: 開発環境のため、ECSタスクはパブリックサブネットで起動します
- **パブリックIP割り当て**: `assign_public_ip = true` でECR/インターネットへのアクセスを可能にしています
- **本番環境への移行**: 本番環境ではNATゲートウェイを追加し、プライベートサブネットで起動することを推奨します

### ログ収集
- **CloudWatch Logsグループ**: 2つのロググループがTerraformで作成されます
  - `/ecs/go-echo-sample-dev/nginx` - nginxコンテナ用
  - `/ecs/go-echo-sample-dev/app` - Go Echoアプリケーション用
- **タスク定義での指定**: 別リポジトリのタスク定義で、各コンテナのlogConfigurationにこれらのロググループを指定してください

### ヘルスチェック
- **ヘルスチェックパス**: デフォルトは `/` です
- **nginx:alpine**: デフォルトでルートパス(`/`)が200を返します
- **本番アプリ**: Go Echoアプリで `/health` エンドポイントを実装してください

### セキュリティ
- **シークレット管理**: すべての`.tfvars`ファイルはgitで無視されます。機密情報には環境変数または外部シークレット管理を使用してください。
- **AWS認証**: `~/.aws`ディレクトリがDockerコンテナにマウントされます。`AWS_PROFILE`環境変数で使用するプロファイルを指定できます。
- **テストポート8081**: 現在は全世界に公開されています。本番環境では特定IPからのみアクセス可能にすることを推奨します。

### その他
- **ボリュームマウント**: コンテナ内で行われた変更はホストファイルシステムに永続化され、その逆も同様です。
- **コンテナポート**: nginxは80番ポート、Go Echoアプリは8080番ポートで動作させてください

## トラブルシューティング

### タスク定義の更新が反映されない
**問題**: `lifecycle { ignore_changes = all }` が設定されているため、Terraformは既存のタスク定義を更新しません。

**解決方法**:
```bash
# Terraformのstateから削除
terraform state rm aws_ecs_task_definition.app

# 再度apply
make apply
```

### ECSサービスのネットワーク設定変更エラー
**問題**: CODE_DEPLOYデプロイコントローラーを使用しているサービスは、ネットワーク設定を直接更新できません。

**エラーメッセージ**: `Unable to update network parameters on services with a CODE_DEPLOY deployment controller`

**解決方法**:
```bash
# サービスを削除
terraform destroy -target=aws_ecs_service.app

# 再作成
make apply
```

### ECRへの接続エラー（プライベートサブネット）
**問題**: プライベートサブネットからECRにアクセスできません。

**エラーメッセージ**: `unable to pull secrets or registry auth: There is a connection issue between the task and Amazon ECR`

**解決方法**:
- 開発環境: パブリックサブネット + `assign_public_ip = true`（現在の設定）
- 本番環境: NATゲートウェイを追加してプライベートサブネットから外部アクセスを可能にする

### ヘルスチェック失敗（404エラー）
**問題**: ヘルスチェックパスが存在しません。

**エラーメッセージ**: `Health checks failed with these codes: [404]`

**解決方法**:
1. nginx:alpineの場合: ヘルスチェックパスを `/` に変更（variables.tf）
2. 本番アプリの場合: Go Echoアプリで `/health` エンドポイントを実装

### コンテナ名の不一致エラー
**問題**: タスク定義のコンテナ名とTerraformの`container_name`が一致していません。

**エラーメッセージ**: `The container nginx does not exist in the task definition`

**解決方法**:
- タスク定義のコンテナ名を "nginx" にする
- または、Terraformの`alb_container_name`変数を変更する
- 両方を一致させることが重要です
