require 'rexml/document'
require_relative '../soap/request'
require_relative 'error'

module SonosRB
  module Service
    class Base
      def initialize(attributes:, base_uri:)
        @service_type = attributes[:serviceType]
        @control_uri = URI.join(base_uri, attributes[:controlURL])
      end

      def name
        service_type.split(':')[-2]
      end

      def call(action, arguments = {})
        response = SOAP::Request.new(control_uri, action, service_type, arguments).perform
        REXML::Document.new(response.body).tap { |document| check_for_fault(document, action) }
      end

      def host
        control_uri.host
      end

      private

      attr_reader :service_type, :control_uri

      def check_for_fault(document, action)
        return unless document.elements["//*[local-name()='Fault']"]

        code = document.elements["//*[local-name()='errorCode']"]&.text || 'unknown'
        raise Error, "#{name} #{action} failed (UPnP error #{code})"
      end
    end
  end
end
