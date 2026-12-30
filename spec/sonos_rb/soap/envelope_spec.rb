require "rexml/document"
require "sonos_rb/soap/envelope"

describe SonosRB::SOAP::Envelope do
  let(:namespace) { 'urn:schemas-upnp-org:service:Example:1' }
  let(:operation) { 'TestAction' }
  let(:arguments) { {foo: 'bar', Bar: 'Baz'} }

  describe '.build' do
    subject { described_class.build(operation, namespace, arguments) }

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

    context 'when an argument contains XML' do
      let(:arguments) { {Meta: '<title>Rock &amp; Roll</title>'} }

      it 'escapes the value so that it survives the round trip' do
        document = REXML::Document.new(subject)
        expect(document.elements['//Meta'].text).to eq '<title>Rock &amp; Roll</title>'
      end
    end

    context 'without arguments' do
      let(:arguments) { {} }
      subject { described_class.build(operation, namespace, arguments) }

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
