require "sonos_rb/soap/envelope"

describe SonosRB::SOAP::Envelope do
  let(:namespace) { 'urn:schemas-upnp-org:service:Example:1' }
  let(:operation) { 'TestAction' }
  let(:arguments) { {foo: 'bar', Bar: 'Baz'} }
  let(:envelope) { described_class.new(operation, namespace, arguments) }

  describe '#to_xml' do
    subject { envelope.to_xml }

    it 'includes the arguments as child elements' do
      expected_xml = <<~XML
        <?xml version="1.0" encoding="utf-8"?>
        <s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/" s:encodingStyle="http://schemas.xmlsoap.org/soap/encoding/">
          <s:Body>
            <u:TestAction xmlns:u="urn:schemas-upnp-org:service:Example:1"><foo>bar</foo><Bar>Baz</Bar></u:TestAction>
          </s:Body>
        </s:Envelope>
      XML
      expect(subject).to eq(expected_xml)
    end

    context 'without arguments' do
      let(:arguments) { {} }
      let(:envelope) { described_class.new(operation, namespace, arguments) }

      it 'generates the correct XML' do
        expected_xml = <<~XML
          <?xml version="1.0" encoding="utf-8"?>
          <s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/" s:encodingStyle="http://schemas.xmlsoap.org/soap/encoding/">
            <s:Body>
              <u:TestAction xmlns:u="urn:schemas-upnp-org:service:Example:1"></u:TestAction>
            </s:Body>
          </s:Envelope>
        XML
        expect(subject).to eq(expected_xml)
      end
    end
  end
end
