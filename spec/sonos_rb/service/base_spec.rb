require "sonos_rb/service/base"

describe SonosRB::Service::Base do
  let(:base_uri) { URI('http://192.168.0.182:1400') }
  let(:attributes) do
    {
      serviceType: 'urn:schemas-upnp-org:service:AVTransport:1',
      controlURL: '/MediaRenderer/AVTransport/Control',
    }
  end
  let(:service) { described_class.new(attributes:, base_uri:) }

  describe '#name' do
    subject { service.name }
    it { is_expected.to eq 'AVTransport' }
  end

  describe '#call' do
    let(:action) { 'GetTransportInfo' }
    let(:response) { instance_double(Net::HTTPResponse, body: '<xml/>') }
    let(:soap_request) { instance_double(SonosRB::SOAP::Request, perform: response) }
    let(:arguments) { {} }

    before do
      allow(SonosRB::SOAP::Request).to receive(:new)
        .with(URI('http://192.168.0.182:1400/MediaRenderer/AVTransport/Control'), action, attributes[:serviceType], arguments)
        .and_return(soap_request)
    end

    subject { service.call(action) }

    it 'performs a SOAP request and returns the XML document' do
      expect(subject).to be_a(REXML::Document)
      expect(subject.to_s).to eq('<xml/>')
    end

    context 'when arguments are provided' do
      let(:arguments) { {Foo: 'Bar'} }

      subject { service.call(action, arguments) }

      it 'performs a SOAP request and returns the XML document' do
        expect(subject).to be_a(REXML::Document)
        expect(subject.to_s).to eq('<xml/>')
      end
    end
  end
end
