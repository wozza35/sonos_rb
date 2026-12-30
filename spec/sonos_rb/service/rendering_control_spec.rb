require "sonos_rb/service/rendering_control"

describe SonosRB::Service::RenderingControl do
  let(:service) { described_class.allocate }
  let(:soap_response) { instance_double(REXML::Document) }

  describe '#get_volume' do
    let(:response) { instance_double(SonosRB::Service::RenderingControl::GetVolumeResponse) }

    before do
      allow(service).to receive(:call)
                          .with('GetVolume', InstanceID: 0, Channel: 'Master')
                          .and_return(soap_response)
      allow(SonosRB::Service::RenderingControl::GetVolumeResponse).to receive(:new).with(soap_response).and_return(response)
    end

    subject { service.get_volume }

    it { is_expected.to eq(response) }

    context 'when a channel is provided' do
      subject { service.get_volume(channel: 'LF') }

      it 'passes the channel through to the SOAP call' do
        expect(service).to receive(:call)
                             .with('GetVolume', InstanceID: 0, Channel: 'LF')
                             .and_return(soap_response)
        subject
      end
    end
  end

  describe '#set_volume' do
    subject { service.set_volume(30) }

    it 'issues a SetVolume SOAP call for the master channel' do
      expect(service).to receive(:call)
                           .with('SetVolume', InstanceID: 0, Channel: 'Master', DesiredVolume: 30)
      subject
    end

    context 'when a channel is provided' do
      subject { service.set_volume(30, channel: 'RF') }

      it 'passes the channel through to the SOAP call' do
        expect(service).to receive(:call)
                             .with('SetVolume', InstanceID: 0, Channel: 'RF', DesiredVolume: 30)
        subject
      end
    end
  end
end
