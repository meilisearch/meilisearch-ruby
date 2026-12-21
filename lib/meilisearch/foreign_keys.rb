# frozen_string_literal: true

module Meilisearch
  # The foreign keys settings of an index.
  #
  # Included in {Index} to keep the class below the RuboCop class-length limit.
  # @see https://www.meilisearch.com/docs/reference/api/settings#foreign-keys Meilisearch API Reference
  module ForeignKeys
    # Get the index's foreign keys.
    #
    # Foreign keys is an experimental feature. Enable it with the `foreignKeys` experimental feature before use.
    #
    # @return [Array<Hash{String => String}>]
    # @see https://www.meilisearch.com/docs/reference/api/settings/get-foreignkeys Meilisearch API Reference
    def foreign_keys
      http_get "/indexes/#{@uid}/settings/foreign-keys"
    end
    alias get_foreign_keys foreign_keys

    # Update the foreign keys setting.
    #
    # @param foreign_keys [Array<Hash{String => String}>] The foreign keys, with `fieldName` and `foreignIndexUid`.
    # @return [Models::Task] The async update task.
    # @see https://www.meilisearch.com/docs/reference/api/settings/update-foreignkeys Meilisearch API Reference
    def update_foreign_keys(foreign_keys)
      response = http_put "/indexes/#{@uid}/settings/foreign-keys", Utils.transform_attributes(foreign_keys)
      Models::Task.new(response, task_endpoint)
    end
    alias foreign_keys= update_foreign_keys

    # Reset the foreign keys setting to its default.
    #
    # @return [Models::Task] The async update task.
    # @see https://www.meilisearch.com/docs/reference/api/settings/reset-foreignkeys Meilisearch API Reference
    def reset_foreign_keys
      response = http_delete "/indexes/#{@uid}/settings/foreign-keys"
      Models::Task.new(response, task_endpoint)
    end
  end
end
