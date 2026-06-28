require "sonos_rb/cli/commands/volume"
require "sonos_rb/service/rendering_control"

describe SonosRB::CLI::Commands::Volume do
  describe ".command_name" do
    subject { described_class.command_name }
    it { is_expected.to eq "volume" }
  end

  describe ".help" do
    subject { described_class.help }

    it 'returns a help message' do
      expect(subject).to be_a(String)
      expect(subject.length).to be > 0
    end
  end

  describe "#execute" do
    let(:response) { instance_double(SonosRB::Service::RenderingControl::GetVolumeResponse, current_volume: 37) }
    let(:service) { instance_double(SonosRB::Service::RenderingControl, get_volume: response) }
    let(:unit) { described_class.new(service) }

    before do
      allow(unit).to receive(:puts)
      allow(unit).to receive(:gets).and_return("\n")
      allow(service).to receive(:set_volume)
    end

    subject { unit.execute }

    it 'displays the current volume' do
      expect(unit).to receive(:puts).with("Current volume: 37")
      subject
    end

    context 'when a valid volume is entered' do
      before { allow(unit).to receive(:gets).and_return("25\n") }

      it 'sets the volume on the service' do
        expect(service).to receive(:set_volume).with(25)
        subject
      end

      it 'confirms the new volume' do
        expect(unit).to receive(:puts).with("Volume set to 25")
        subject
      end
    end

    context 'when zero is entered' do
      before { allow(unit).to receive(:gets).and_return("0\n") }

      it 'sets the volume to zero' do
        expect(service).to receive(:set_volume).with(0)
        subject
      end
    end

    context 'when the input is blank' do
      it 'does not change the volume' do
        expect(service).to_not receive(:set_volume)
        subject
      end
    end

    context 'when the volume is out of range' do
      before { allow(unit).to receive(:gets).and_return("150\n") }

      it 'prints an error' do
        expect(unit).to receive(:puts).with("Invalid volume.")
        subject
      end

      it 'does not change the volume' do
        expect(service).to_not receive(:set_volume)
        subject
      end
    end

    context 'when the input is not a number' do
      before { allow(unit).to receive(:gets).and_return("loud\n") }

      it 'does not change the volume' do
        expect(service).to_not receive(:set_volume)
        subject
      end
    end
  end
end
