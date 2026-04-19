module SonosRB
  module SOAP
    class Envelope
      def initialize(operation, namespace, arguments)
        @operation = operation
        @namespace = namespace
        @arguments = arguments
      end

      def to_xml
        <<~XML
          <?xml version="1.0" encoding="utf-8"?>
          <s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/" s:encodingStyle="http://schemas.xmlsoap.org/soap/encoding/">
            <s:Body>
              <u:#{operation} xmlns:u="#{namespace}">#{arguments_xml}</u:#{operation}>
            </s:Body>
          </s:Envelope>
        XML
      end

      private

      attr_reader :operation, :namespace, :arguments

      def arguments_xml
        arguments.map { |key, value| "<#{key}>#{value}</#{key}>" }.join
      end
    end
  end
end
