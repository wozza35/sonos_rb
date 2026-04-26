require "sonos_rb/device/zone_player"
require "sonos_rb/service"

describe SonosRB::Device::ZonePlayer do
  let(:attributes) do
    {
      deviceType: 'urn:schemas-upnp-org:device:ZonePlayer:1',
      roomName: 'Bedroom',
      displayName: 'Arc',
      softwareVersion: '94.1-75110',
      hardwareVersion: '1.27.1.12-2.2',
      serialNum: '38-42-0M-E8-6A-35:D',
      MACAddress: '38:42:0B:E5:1A:35',
      zoneType: '21'
    }
  end
  let(:zone_player) { described_class.new(attributes) }

  it 'is a Device::Base' do
    expect(zone_player).to be_a(SonosRB::Device::Base)
  end

  describe '#room_name' do
    subject { zone_player.room_name }
    it { is_expected.to eq 'Bedroom' }
  end

  describe '#display_name' do
    subject { zone_player.display_name }
    it { is_expected.to eq 'Arc' }
  end

  describe '#software_version' do
    subject { zone_player.software_version }
    it { is_expected.to eq '94.1-75110' }
  end

  describe '#hardware_version' do
    subject { zone_player.hardware_version }
    it { is_expected.to eq '1.27.1.12-2.2' }
  end

  describe '#serial_number' do
    subject { zone_player.serial_number }
    it { is_expected.to eq '38-42-0M-E8-6A-35:D' }
  end

  describe '#mac_address' do
    subject { zone_player.mac_address }
    it { is_expected.to eq '38:42:0B:E5:1A:35' }
  end

  describe '#zone_type' do
    subject { zone_player.zone_type }
    it { is_expected.to eq '21' }
  end

  describe '#coordinator_udns' do
    let(:udns) { %w[uuid:RINCON_1 uuid:RINCON_2] }
    let(:state) { instance_double(SonosRB::Service::ZoneGroupTopology::GetZoneGroupStateResponse, coordinator_udns: udns) }
    let(:topology) { instance_double(SonosRB::Service::ZoneGroupTopology, name: 'ZoneGroupTopology', get_zone_group_state: state) }
    let(:zone_player) { described_class.new(attributes, services: [topology]) }

    subject { zone_player.coordinator_udns }

    it { is_expected.to eq udns }
  end
end
