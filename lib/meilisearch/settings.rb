# frozen_string_literal: true

require 'meilisearch/foreign_keys'

module Meilisearch
  # The settings API of an index.
  #
  # Included in {Index} to keep the class within the RuboCop class-length
  # limit. Foreign keys live in {ForeignKeys}.
  module Settings
    include ForeignKeys

    # Get all index settings.
    #
    # @return [Hash{String => Object}] See the {settings object}[https://www.meilisearch.com/docs/reference/api/settings#settings-object].
    # @see https://www.meilisearch.com/docs/reference/api/settings#all-settings Meilisearch API Reference
    def settings
      http_get "/indexes/#{@uid}/settings"
    end
    alias get_settings settings

    # Update index settings.
    #
    # @param settings [Hash{Symbol => Object}] The new settings.
    #   Settings missing from this parameter are not affected.
    #   See {all settings}[https://www.meilisearch.com/docs/reference/api/settings#body].
    #
    # @return [Models::Task] The setting update async task.
    # @see https://www.meilisearch.com/docs/reference/api/settings#update-settings Meilisearch API Reference
    def update_settings(settings)
      attributes = Utils.transform_settings(settings)
      attributes['foreignKeys'] = Utils.transform_attributes(attributes['foreignKeys']) if attributes.key?('foreignKeys')

      response = http_patch "/indexes/#{@uid}/settings", attributes
      Models::Task.new(response, task_endpoint)
    end
    alias settings= update_settings

    # Reset all index settings to defaults.
    #
    # @return [Models::Task] The setting update async task.
    # @see https://www.meilisearch.com/docs/reference/api/settings#reset-settings Meilisearch API Reference
    def reset_settings
      response = http_delete "/indexes/#{@uid}/settings"
      Models::Task.new(response, task_endpoint)
    end
  end
end
