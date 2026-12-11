# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'systemd with timesyncd settings' do
  # systemd-timesyncd never starts in a container (ConditionVirtualization),
  # so manage it stopped and verify the configuration it would read on start.
  # timedatectl show-timesync also needs the daemon and cannot be used here.
  let(:manifest) do
    <<~PUPPET
      class { 'systemd':
        manage_timesyncd    => true,
        timesyncd_ensure    => 'stopped',
        ntp_server          => ['192.0.2.1', '192.0.2.2'],
        fallback_ntp_server => '192.0.2.3',
      }
    PUPPET
  end

  it_behaves_like 'an idempotent resource'

  describe command('systemd-analyze cat-config systemd/timesyncd.conf') do
    its(:stdout) { is_expected.to match(%r{^NTP = 192\.0\.2\.1 192\.0\.2\.2$}) }
    its(:stdout) { is_expected.to match(%r{^FallbackNTP = 192\.0\.2\.3$}) }
  end

  describe service('systemd-timesyncd') do
    it { is_expected.not_to be_running }
    it { is_expected.not_to be_enabled }
  end
end
