require 'rexml/document'
require_relative '../base'

module SonosRB
  module Service
    class AVTransport < Base
      class GetPositionInfoResponse
        def initialize(response)
          @response = response
        end

        def track_uri
          value('TrackURI')
        end

        # Position in the queue, counting from 1
        def track_number
          value('Track').to_i
        end

        def title
          metadata('title')
        end

        def artist
          metadata('creator')
        end

        def album
          metadata('album')
        end

        # Seconds, or nil when the source has no duration (e.g. radio)
        def duration
          seconds(value('TrackDuration'))
        end

        def position
          seconds(value('RelTime'))
        end

        private

        def value(name)
          text = @response.elements["//#{name}"]&.text
          text unless text.nil? || text.empty? || text == 'NOT_IMPLEMENTED'
        end

        def metadata(name)
          metadata_doc&.elements&.[]("//*[local-name()='#{name}']")&.text
        end

        def metadata_doc
          return @metadata_doc if defined?(@metadata_doc)

          xml = value('TrackMetaData')
          @metadata_doc = xml && REXML::Document.new(xml)
        rescue REXML::ParseException
          @metadata_doc = nil
        end

        def seconds(time)
          return unless time&.match?(/\A\d+:\d\d:\d\d/)

          time.split(':').map(&:to_i).reduce { |total, part| (total * 60) + part }
        end
      end
    end
  end
end
