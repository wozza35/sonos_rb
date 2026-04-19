module SonosRB
  module SOAP
    module Envelope
      def self.build(operation, namespace, arguments)
        arguments_xml = arguments.map { |key, value| "<#{key}>#{value}</#{key}>" }.join
        <<~XML
          <?xml version="1.0" encoding="utf-8"?>
          <s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/" s:encodingStyle="http://schemas.xmlsoap.org/soap/encoding/">
            <s:Body>
              <u:#{operation} xmlns:u="#{namespace}">#{arguments_xml}</u:#{operation}>
            </s:Body>
          </s:Envelope>
        XML
      end
    end
  end
end
