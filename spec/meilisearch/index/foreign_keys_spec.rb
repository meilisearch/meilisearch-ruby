# frozen_string_literal: true

require 'meilisearch'

RSpec.describe 'Meilisearch::Index - Foreign keys' do
  let(:index) { Meilisearch::Index.new('movies', 'http://localhost:7700', 'masterKey') }
  let(:foreign_keys) do
    [
      {
        'fieldName' => 'actor_id',
        'foreignIndexUid' => 'actors'
      }
    ]
  end
  let(:task) do
    {
      'taskUid' => 1,
      'indexUid' => 'movies',
      'status' => 'enqueued',
      'type' => 'settingsUpdate',
      'enqueuedAt' => '2026-12-08T00:00:00Z'
    }
  end

  describe '#foreign_keys' do
    it 'gets the foreign keys setting' do
      expect(index).to receive(:http_get).with('/indexes/movies/settings/foreign-keys').and_return(foreign_keys)

      expect(index.foreign_keys).to eq(foreign_keys)
    end
  end

  describe '#update_foreign_keys' do
    it 'updates the foreign keys setting' do
      payload = [{ field_name: 'actor_id', foreign_index_uid: 'actors' }]

      expect(index).to receive(:http_put).with(
        '/indexes/movies/settings/foreign-keys',
        foreign_keys
      ).and_return(task)

      result = index.update_foreign_keys(payload)

      expect(result).to be_a(Meilisearch::Models::Task)
      expect(result.uid).to eq(1)
    end
  end

  describe '#reset_foreign_keys' do
    it 'resets the foreign keys setting' do
      expect(index).to receive(:http_delete).with(
        '/indexes/movies/settings/foreign-keys'
      ).and_return(task)

      result = index.reset_foreign_keys

      expect(result).to be_a(Meilisearch::Models::Task)
      expect(result.uid).to eq(1)
    end
  end

  describe '#update_settings' do
    it 'transforms nested foreign key attributes' do
      expect(index).to receive(:http_patch).with(
        '/indexes/movies/settings',
        { 'foreignKeys' => [{ 'fieldName' => 'actor_id', 'foreignIndexUid' => 'actors' }] }
      ).and_return(task)

      result = index.update_settings(
        foreign_keys: [{ field_name: 'actor_id', foreign_index_uid: 'actors' }]
      )

      expect(result).to be_a(Meilisearch::Models::Task)
      expect(result.uid).to eq(1)
    end
  end
end
