# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'systemd with journald settings' do
  let(:manifest) do
    <<~PUPPET
      class { 'systemd':
        journald_settings => {
          'SystemMaxUse'     => '50M',
          'ForwardToConsole' => 'no',
        },
      }
    PUPPET
  end

  it_behaves_like 'an idempotent resource'

  describe file('/etc/systemd/journald.conf') do
    it { is_expected.to be_file }
    its(:content) { is_expected.to include 'SystemMaxUse = 50M' }
    its(:content) { is_expected.to include 'ForwardToConsole = no' }
  end

  # systemd-analyze shows the configuration systemd-journald actually reads
  describe command('systemd-analyze cat-config systemd/journald.conf') do
    its(:stdout) { is_expected.to match(%r{^SystemMaxUse = 50M$}) }
    its(:stdout) { is_expected.to match(%r{^ForwardToConsole = no$}) }
  end

  describe service('systemd-journald') do
    it { is_expected.to be_running }
  end
end
