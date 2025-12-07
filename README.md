
1. ビルド

```bash
# 公式 SDK 用イメージ
docker build -f Dockerfile.openai-ruby -t openai-official .

# alexrudall 版 用イメージ
docker build -f Dockerfile.ruby-openai -t ruby-openai-gem .
```

2. 同じスクリプトを両方で実行して比較

たとえば scripts/test_chat.rb を用意しておいて：

```bash
# 公式 SDK で実行
docker run --rm -it \
  -v "$PWD":/work \
  -e OPENAI_API_KEY=your_api_key \
  openai-official \
  ruby scripts/test_chat.rb

# alexrudall 版で実行
docker run --rm -it \
  -v "$PWD":/work \
  -e OPENAI_API_KEY=your_api_key \
  ruby-openai-gem \
  ruby scripts/test_chat.rb
```

こうすると、
同じ Ruby バージョン (3.4)
同じ Ruby スクリプト
違う Gem（コンテナイメージ）
という条件で、安全に比較できます。
