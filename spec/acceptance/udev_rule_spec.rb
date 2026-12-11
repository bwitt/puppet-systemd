# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'systemd::udev::rule' do
  let(:rules) do
    [
      'ACTION=="add", KERNEL=="acceptance*", SYMLINK+="acceptance"',
    ]
  end

  # The beaker images have no udev package, so /etc/udev does not exist.
  let(:udev_setup) do
    <<~PUPPET
      file { '/etc/udev':
        ensure => directory,
      }

      file { '/etc/udev/rules.d':
        ensure  => directory,
        require => File['/etc/udev'],
      }
    PUPPET
  end

  context 'with a udev rule' do
    let(:manifest) do
      <<~PUPPET
        #{udev_setup}

        systemd::udev::rule { 'acceptance.rules':
          rules => #{rules},
        }
      PUPPET
    end

    it_behaves_like 'an idempotent resource'

    describe file('/etc/udev/rules.d/acceptance.rules') do
      it { is_expected.to be_file }
      it { is_expected.to be_mode 444 }
      it { is_expected.to be_owned_by 'root' }
      its(:content) { is_expected.to include '# This file managed by Puppet - DO NOT EDIT' }
      its(:content) { is_expected.to include rules.first }
    end
  end

  # manage_udevd and udev_reload are not covered here: without the udev
  # package there is no systemd-udevd unit to start and no udevadm to reload.
  context 'with ensure absent' do
    let(:manifest) do
      <<~PUPPET
        #{udev_setup}

        systemd::udev::rule { 'acceptance.rules':
          ensure => absent,
          rules  => #{rules},
        }
      PUPPET
    end

    it_behaves_like 'an idempotent resource'

    describe file('/etc/udev/rules.d/acceptance.rules') do
      it { is_expected.not_to exist }
    end
  end
end
