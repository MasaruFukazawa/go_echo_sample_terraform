FROM hashicorp/terraform:latest

# 作業ディレクトリの設定
WORKDIR /terraform

# Terraformファイルをコピー
COPY . .

# Terraformの初期化
RUN terraform init

# デフォルトコマンド
CMD ["terraform", "plan"]
