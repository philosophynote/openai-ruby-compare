# scripts/shared_test_file.rb
# 共通のテストファイル生成処理

require "fileutils"

TEST_DIR  = "tmp"
TEST_FILE = File.join(TEST_DIR, "upload_test.jsonl")

def prepare_test_file
  FileUtils.mkdir_p(TEST_DIR)

  unless File.exist?(TEST_FILE)
    File.write(
      TEST_FILE,
      <<~JSONL
        {"prompt": "Hello ->", "completion": " hi"}
        {"prompt": "I am sad ->", "completion": " sad"}
      JSONL
    )
  end

  TEST_FILE
end
