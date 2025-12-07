# scripts/shared_image_file.rb
# 共通の画像テスト用ヘルパ

require "fileutils"

TMP_DIR = "tmp"

def prepare_input_image
  path = ENV["INPUT_IMAGE_PATH"]

  unless path && File.exist?(path)
    abort <<~MSG
      [ERROR] 入力画像が見つかりません。
      環境変数 INPUT_IMAGE_PATH に既存の画像ファイルのパスを指定してください。
        例: export INPUT_IMAGE_PATH=./images/original.png
    MSG
  end

  path
end

def ensure_tmp_dir
  FileUtils.mkdir_p(TMP_DIR)
end
