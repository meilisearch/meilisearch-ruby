# frozen_string_literal: true

RSpec.describe 'Meilisearch::Client - Webhooks' do
  let(:webhook_url) { 'https://example.com/webhook' }
  let(:webhook_options) do
    {
      url: webhook_url,
      headers: {
        'Authorization' => 'Bearer SECURITY_KEY',
        'X-Custom-Header' => 'test'
      }
    }
  end

  def clear_webhooks
    client.webhooks['results'].each do |webhook|
      client.delete_webhook(webhook['uuid'])
    rescue Meilisearch::ApiError
      nil
    end
  end

  before { clear_webhooks }
  after { clear_webhooks }

  describe '#create_webhook' do
    it 'creates a webhook and keeps header names unchanged' do
      webhook = client.create_webhook(webhook_options)

      expect(webhook['uuid']).to be_a(String)
      expect(webhook['url']).to eq(webhook_url)
      expect(webhook['headers']).to include('X-Custom-Header' => 'test')
      expect(webhook['isEditable']).to be(true)
    end

    it 'creates a webhook without headers' do
      webhook = client.create_webhook(url: webhook_url)

      expect(webhook['url']).to eq(webhook_url)
      expect(webhook['headers']).to eq({})
    end
  end

  describe '#webhooks' do
    it 'lists all webhooks' do
      webhook = client.create_webhook(webhook_options)

      expect(client.webhooks).to eq('results' => [webhook])
    end
  end

  describe '#webhook' do
    it 'gets a single webhook' do
      webhook = client.create_webhook(webhook_options)

      expect(client.webhook(webhook['uuid'])).to eq(webhook)
    end
  end

  describe '#update_webhook' do
    it 'updates the url and merges headers' do
      webhook = client.create_webhook(webhook_options)

      updated = client.update_webhook(
        webhook['uuid'],
        url: 'https://example.com/new-webhook',
        headers: { 'X-Custom-Header' => 'updated' }
      )

      expect(updated['url']).to eq('https://example.com/new-webhook')
      expect(updated['headers']).to include('X-Custom-Header' => 'updated')
      expect(updated['headers']).to have_key('Authorization')
    end

    it 'removes a header when its value is nil' do
      webhook = client.create_webhook(webhook_options)

      updated = client.update_webhook(webhook['uuid'], headers: { 'X-Custom-Header' => nil })

      expect(updated['headers']).not_to have_key('X-Custom-Header')
    end
  end

  describe '#delete_webhook' do
    it 'deletes a webhook' do
      webhook = client.create_webhook(webhook_options)

      client.delete_webhook(webhook['uuid'])

      expect(client.webhooks).to eq('results' => [])
    end

    it 'raises an error for an unknown webhook' do
      expect do
        client.delete_webhook('00000000-0000-0000-0000-000000000000')
      end.to raise_error(Meilisearch::ApiError)
    end
  end
end
