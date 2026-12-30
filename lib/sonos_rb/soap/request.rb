require 'net/http'
require_relative 'envelope'

module SonosRB
  module SOAP
    class Request
      OPEN_TIMEOUT = 5
      READ_TIMEOUT = 15

      def initialize(uri, operation, namespace, arguments)
        @uri = uri
        @operation = operation
        @namespace = namespace
        @arguments = arguments
      end

      def perform
        http = Net::HTTP.new(uri.hostname, uri.port)
        http.open_timeout = OPEN_TIMEOUT
        http.read_timeout = READ_TIMEOUT
        http.request(build_post)
      end

      private

      attr_reader :uri, :operation, :namespace, :arguments

      def build_post
        Net::HTTP::Post.new(uri).tap do |request|
          request.initialize_http_header(headers)
          request.body = request_body
        end
      end

      def headers
        {
          'Content-Type' => 'text/xml; charset="utf-8"',
          'SOAPACTION' => "\"#{namespace}##{operation}\"",
        }
      end

      def request_body
        Envelope.build(operation, namespace, arguments)
      end
    end
  end
end
