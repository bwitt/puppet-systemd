# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'systemd with coredump settings' do
  let(:manifest) do
    <<~PUPPET
      class { 'systemd':
        manage_coredump    => true,
        coredump_settings  => {
          'Storage'        => 'journal',
          'ProcessSizeMax' => '2G',
        },
        coredump_backtrace => true,
      }
    PUPPET
  end

  it_behaves_like 'an idempotent resource'

  describe command('systemd-analyze cat-config systemd/coredump.conf') do
    its(:stdout) { is_expected.to match(%r{^Storage = journal$}) }
    its(:stdout) { is_expected.to match(%r{^ProcessSizeMax = 2G$}) }
  end

  # The beaker images have no systemd-coredump package, so only the drop-in
  # can be asserted, not the unit it belongs to.
  describe file('/etc/systemd/system/systemd-coredump@.service.d/coredump_backtrace.conf') do
    it { is_expected.to be_file }
    it { is_expected.to be_mode 444 }
    its(:content) { is_expected.to include 'ExecStart=-/usr/lib/systemd/systemd-coredump --backtrace' }
  end
end
