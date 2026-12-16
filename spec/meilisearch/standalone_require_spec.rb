# frozen_string_literal: true

require 'open3'
require 'rbconfig'

# The spec process already loads libraries the gem relies on (e.g. `time`, or `base64` through `jwt`),
# so the gem is loaded in a fresh Ruby process to catch missing requires and gem dependencies.
RSpec.describe 'Loading meilisearch in a fresh Ruby process' do
  def run_ruby(code)
    Open3.capture2e(RbConfig.ruby, '-I', File.expand_path('../../lib', __dir__), '-e', "require 'meilisearch'; #{code}")
  end

  it 'loads the gem' do
    output, status = run_ruby('')
    expect(status).to be_success, output
  end

  it 'generates a tenant token' do
    output, status = run_ruby(<<~RUBY)
      client = Meilisearch::Client.new('http://localhost:7700', 'masterKey')
      print client.generate_tenant_token('uid', ['*'], api_key: 'a' * 32)
    RUBY
    expect(status).to be_success, output
    expect(output.split('.').size).to eq(3)
  end

  it 'parses the index timestamps' do
    output, status = run_ruby(<<~RUBY)
      index = Meilisearch::Index.new('uid', 'http://localhost:7700', 'masterKey')
      index.send(:set_base_properties, 'createdAt' => '2024-01-02T03:04:05Z', 'updatedAt' => '2024-01-02T03:04:05Z')
      print index.created_at.year
    RUBY
    expect(status).to be_success, output
    expect(output).to eq('2024')
  end
end
