require "sonos_rb/network"
require "sonos_rb/service"

describe SonosRB::Network do
  let(:coordinator_udns) { %w[uuid:RINCON_1 uuid:RINCON_3] }
  let(:state) { instance_double(SonosRB::Service::ZoneGroupTopology::GetZoneGroupStateResponse, coordinator_udns: coordinator_udns) }
  let(:topology) { instance_double(SonosRB::Service::ZoneGroupTopology, name: 'ZoneGroupTopology', get_zone_group_state: state) }

  let(:zone_player_1) { instance_double(SonosRB::Device::ZonePlayer, udn: 'uuid:RINCON_1', all_services: [topology]) }
  let(:zone_player_2) { instance_double(SonosRB::Device::ZonePlayer, udn: 'uuid:RINCON_2') }
  let(:zone_player_3) { instance_double(SonosRB::Device::ZonePlayer, udn: 'uuid:RINCON_3') }
  let(:zone_players) { [zone_player_1, zone_player_2, zone_player_3] }

  describe 'class methods' do
    describe '.discover' do
      let(:locations) { 3.times.map { instance_double(SonosRB::SSDP::Location) } }
      let(:scanner) { instance_double(SonosRB::SSDP::Scanner, scan: locations) }

      subject { described_class.discover }

      before do
        allow(SonosRB::SSDP::Scanner).to receive(:new).with(described_class::SEARCH_TARGET).and_return(scanner)
        locations.each_with_index do |loc, i|
          allow(SonosRB::DeviceDescription).to receive(:new).with(loc).and_return(
            instance_double(SonosRB::DeviceDescription, fetch: zone_players[i])
          )
        end
      end

      it 'returns a Network instantiated with every discovered ZonePlayer' do
        result = double
        expect(described_class).to receive(:new).with(zone_players).and_return result
        expect(subject).to be result
      end
    end

    describe '.from_host' do
      let(:url) { 'http://192.168.0.56:1400/xml/device_description.xml' }
      let(:state) do
        instance_double(
          SonosRB::Service::ZoneGroupTopology::GetZoneGroupStateResponse,
          coordinator_udns: coordinator_udns,
          coordinator_locations: [url]
        )
      end

      subject { described_class.from_host('192.168.0.182') }

      before do
        { 'http://192.168.0.182:1400/xml/device_description.xml' => zone_player_1, url => zone_player_3 }.each do |location_url, zone_player|
          location = instance_double(SonosRB::SSDP::Location)
          allow(SonosRB::SSDP::Location).to receive(:new).with(location_url).and_return(location)
          allow(SonosRB::DeviceDescription).to receive(:new).with(location).and_return(
            instance_double(SonosRB::DeviceDescription, fetch: zone_player)
          )
        end
      end

      it 'returns a Network of the coordinators known to that speaker' do
        expect(subject.zone_players).to eq [zone_player_3]
      end
    end
  end

  describe 'instance methods' do
    let(:network) { described_class.new(zone_players) }

    describe '#zone_players' do
      subject { network.zone_players }

      it { is_expected.to eq zone_players }
    end

    describe '#coordinators' do
      subject { network.coordinators }

      it { is_expected.to eq [zone_player_1, zone_player_3] }

      context 'when no zone players were found' do
        let(:zone_players) { [] }

        it { is_expected.to eq [] }
      end

      it 'memoizes the request to obtain the coordinator udns' do
        expect(topology).to receive(:get_zone_group_state).once.and_return(state)
        2.times { network.coordinators }
      end
    end
  end
end
