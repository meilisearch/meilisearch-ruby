# frozen_string_literal: true

require 'meilisearch'

RSpec.describe Meilisearch::Client do
  let(:client) { described_class.new('http://localhost:7700', 'masterKey') }
  let(:template) do
    {
      kind: 'inlineDocumentTemplate',
      inline: 'Hello, {{doc.name}}!'
    }
  end
  let(:rendered) do
    {
      'template' => 'Hello, {{doc.name}}!',
      'rendered' => 'Hello, Ada!'
    }
  end

  describe '#render_template' do
    it 'posts the template and input to the render-template route' do
      input = { kind: 'inlineDocument', inline: { 'name' => 'Ada' } }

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
      expect(client).to receive(:http_post).with(
        '/render-template',
        { 'template' => { 'kind' => 'inlineDocumentTemplate', 'inline' => 'Hello, {{doc.name}}!' } }
      ).and_return(rendered)

      client.render_template(template)
    end
  end
end
