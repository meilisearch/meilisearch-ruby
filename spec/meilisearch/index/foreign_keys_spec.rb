# frozen_string_literal: true

require 'meilisearch'

RSpec.describe 'Meilisearch::Index - Foreign keys' do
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

  context 'with stubbed HTTP' do
    let(:index) { Meilisearch::Index.new('movies', URL, MASTER_KEY) }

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

  context 'against a live Meilisearch server' do
    let(:uid) { random_uid }
    let(:actors_uid) { "actors-#{uid}" }
    let(:index) { client.index(uid) }

    around do |example|
      enable_foreign_keys(true)
      example.run
    ensure
      enable_foreign_keys(false)
    end

    before do
      client.create_index(uid).await
      client.create_index(actors_uid).await
    end

    it 'returns an empty array by default' do
      expect(index.foreign_keys).to eq([])
    end

    it 'updates and resets foreign keys' do
      update_task = index.update_foreign_keys(
        [{ field_name: 'actor_id', foreign_index_uid: actors_uid }]
      )

      expect(update_task).to be_a(Meilisearch::Models::Task)
      expect(update_task.type).to eq('settingsUpdate')
      expect(update_task.await).to be_succeeded

      expected = [{ 'fieldName' => 'actor_id', 'foreignIndexUid' => actors_uid }]
      expect(index.foreign_keys).to eq(expected)
      expect(index.get_foreign_keys).to eq(expected)

      reset_task = index.reset_foreign_keys

      expect(reset_task).to be_a(Meilisearch::Models::Task)
      expect(reset_task.await).to be_succeeded
      expect(index.foreign_keys).to eq([])
    end

    it 'updates foreign keys through update_settings' do
      update_task = index.update_settings(
        foreign_keys: [{ field_name: 'actor_id', foreign_index_uid: actors_uid }]
      )

      expect(update_task).to be_a(Meilisearch::Models::Task)
      expect(update_task.await).to be_succeeded
      expect(index.settings).to include(
        'foreignKeys' => [{ 'fieldName' => 'actor_id', 'foreignIndexUid' => actors_uid }]
      )
    end

    it 'provides aliases for reading and writing foreign keys' do
      expect(index.method(:get_foreign_keys) == index.method(:foreign_keys)).to be_truthy
      expect(index.method(:foreign_keys=) == index.method(:update_foreign_keys)).to be_truthy
    end
  end
end
