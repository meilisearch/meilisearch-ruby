# frozen_string_literal: true

require 'meilisearch'

RSpec.describe Meilisearch::Client do
  let(:client) { described_class.new(URL, MASTER_KEY) }
  let(:template) do
    {
      kind: 'inlineDocumentTemplate',
      inline: 'Hello, {{doc.name}}!'
    }
  end

  describe '#render_template' do
    it 'posts the template and input to the render-template route' do
      input = { kind: 'inlineDocument', inline: { 'name' => 'Ada' } }
      rendered = {
        'template' => 'Hello, {{doc.name}}!',
        'rendered' => 'Hello, Ada!'
      }

      expect(client).to receive(:http_post).with(
        '/render-template',
        {
          'template' => { 'kind' => 'inlineDocumentTemplate', 'inline' => 'Hello, {{doc.name}}!' },
          'input' => { 'kind' => 'inlineDocument', 'inline' => { 'name' => 'Ada' } }
        }
      ).and_return(rendered)

      expect(client.render_template(template, input)).to eq(rendered)
    end

    it 'omits the input when it is not given' do
      rendered = { 'template' => 'Hello, {{doc.name}}!', 'rendered' => nil }

      expect(client).to receive(:http_post).with(
        '/render-template',
        { 'template' => { 'kind' => 'inlineDocumentTemplate', 'inline' => 'Hello, {{doc.name}}!' } }
      ).and_return(rendered)

      client.render_template(template)
    end

    it 'renders a template with input against a live Meilisearch server' do
      input = { kind: 'inlineDocument', inline: { 'name' => 'Ada' } }

      expect(client.render_template(template, input)).to eq(
        'template' => 'Hello, {{doc.name}}!',
        'rendered' => 'Hello, Ada!'
      )
    end

    it 'renders a template without input against a live Meilisearch server' do
      expect(client.render_template(template)).to eq(
        'template' => 'Hello, {{doc.name}}!',
        'rendered' => nil
      )
    end
  end
end
