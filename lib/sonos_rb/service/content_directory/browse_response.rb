require 'rexml/document'
require_relative '../base'

module SonosRB
  module Service
    class ContentDirectory < Base
      class BrowseResponse
        Item = Data.define(:uri, :title, :artist, :album)

        def initialize(response)
          @response = response
        end

        def total
          @response.elements['//TotalMatches'].text.to_i
        end

        def items
          REXML::Document.new(@response.elements['//Result'].text).root.elements.collect('item') do |element|
            texts = element.elements.to_h { |child| [child.name, child.text] }
            Item.new(uri: texts['res'], title: texts['title'], artist: texts['creator'], album: texts['album'])
          end
        end
      end
    end
  end
end
