require "sonos_rb/cli/commands/deselect"
require "sonos_rb/cli/session"

describe SonosRB::CLI::Commands::Deselect do
  describe ".command_name" do
    subject { described_class.command_name }
    it { is_expected.to eq "deselect" }
  end

  describe ".help" do
    subject { described_class.help }

    it 'returns a help message' do
      expect(subject).to be_a(String)
      expect(subject.length).to be > 0
    end
  end

  describe "#execute" do
    let(:store) { SonosRB::CLI::Session.new }
    let(:unit) { described_class.new(store) }

    before do
      allow(unit).to receive(:puts)
      store.selected_coordinator = double("coordinator")
    end

    subject { unit.execute }

    it 'clears the selected coordinator' do
      subject
      expect(store.selected_coordinator).to be_nil
    end
  end
end
