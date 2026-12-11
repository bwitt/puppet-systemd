# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'systemd::modules_load' do
  let(:content) { "loop\n" }

  context 'with a modules-load.d entry' do
    let(:manifest) do
      <<~PUPPET
        systemd::modules_load { 'acceptance.conf':
          content => '#{content}',
        }
      PUPPET
    end

    it_behaves_like 'an idempotent resource'

    describe file('/etc/modules-load.d/acceptance.conf') do
      it { is_expected.to be_file }
      it { is_expected.to be_mode 444 }
      it { is_expected.to be_owned_by 'root' }
      its(:content) { is_expected.to eq content }
    end

    # The container kernel has no loadable modules, and systemd skips
    # systemd-modules-load.service in containers (ConditionVirtualization),
    # so there is no loaded module to assert.
  end

  context 'with ensure absent' do
    let(:manifest) do
      <<~PUPPET
        systemd::modules_load { 'acceptance.conf':
          ensure  => absent,
          content => '#{content}',
        }
      PUPPET
    end

    it_behaves_like 'an idempotent resource'

    describe file('/etc/modules-load.d/acceptance.conf') do
      it { is_expected.not_to exist }
    end
  end
end
