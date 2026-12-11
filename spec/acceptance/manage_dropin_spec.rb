# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'systemd::manage_unit and systemd::manage_dropin' do
  let(:manifest) do
    <<~PUPPET
      systemd::manage_unit { 'acceptance-managed.service':
        unit_entry    => {
          'Description' => 'Managed by acceptance test',
        },
        service_entry => {
          'Type'            => 'oneshot',
          'RemainAfterExit' => true,
          'ExecStart'       => '/bin/true',
        },
        install_entry => {
          'WantedBy' => 'multi-user.target',
        },
        enable        => true,
        active        => true,
      }

      systemd::manage_dropin { 'acceptance-extra.conf':
        unit          => 'acceptance-managed.service',
        unit_entry    => {
          'Description' => 'Managed by acceptance drop-in',
        },
        service_entry => {
          'Environment' => ['ACCEPTANCE=yes'],
        },
      }
    PUPPET
  end

  it_behaves_like 'an idempotent resource'

  describe command('systemctl cat acceptance-managed.service') do
    its(:stdout) { is_expected.to include '/etc/systemd/system/acceptance-managed.service' }
    its(:stdout) { is_expected.to include '/etc/systemd/system/acceptance-managed.service.d/acceptance-extra.conf' }
  end

  describe command('systemctl show --property=Description --value acceptance-managed.service') do
    its(:stdout) { is_expected.to eq "Managed by acceptance drop-in\n" }
  end

  describe command('systemctl show --property=Environment --value acceptance-managed.service') do
    its(:stdout) { is_expected.to eq "ACCEPTANCE=yes\n" }
  end

  describe service('acceptance-managed.service') do
    it { is_expected.to be_running }
    it { is_expected.to be_enabled }
  end
end
