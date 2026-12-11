# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'systemd with logind settings' do
  let(:manifest) do
    <<~PUPPET
      class { 'systemd':
        manage_logind   => true,
        logind_settings => {
          'RemoveIPC'        => 'no',
          'KillExcludeUsers' => ['root', 'nobody'],
        },
      }
    PUPPET
  end

  it_behaves_like 'an idempotent resource'

  describe command('systemd-analyze cat-config systemd/logind.conf') do
    its(:stdout) { is_expected.to match(%r{^RemoveIPC = no$}) }
    its(:stdout) { is_expected.to match(%r{^KillExcludeUsers = root nobody$}) }
  end

  # The module notifies the service, so the running logind reports the new value
  describe command('busctl get-property org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager RemoveIPC') do
    its(:stdout) { is_expected.to eq "b false\n" }
  end

  describe service('systemd-logind') do
    it { is_expected.to be_running }
  end
end
