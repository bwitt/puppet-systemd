# frozen_string_literal: true

require 'spec_helper_acceptance'

describe 'systemd::tmpfile' do
  let(:tmpfile_content) { "d /run/acceptance-tmpfiles 0755 root root -\n" }

  context 'with a tmpfile entry' do
    let(:manifest) do
      <<~PUPPET
        systemd::tmpfile { 'acceptance.conf':
          content => '#{tmpfile_content}',
        }
      PUPPET
    end

    it_behaves_like 'an idempotent resource'

    describe file('/etc/tmpfiles.d/acceptance.conf') do
      it { is_expected.to be_file }
      it { is_expected.to be_mode 444 }
      it { is_expected.to be_owned_by 'root' }
      its(:content) { is_expected.to eq tmpfile_content }
    end

    # The file notifies systemd::tmpfiles, which runs systemd-tmpfiles --create
    describe file('/run/acceptance-tmpfiles') do
      it { is_expected.to be_directory }
      it { is_expected.to be_mode 755 }
    end

    describe command('systemd-tmpfiles --cat-config') do
      its(:stdout) { is_expected.to include tmpfile_content }
    end
  end

  context 'with ensure absent' do
    let(:manifest) do
      <<~PUPPET
        systemd::tmpfile { 'acceptance.conf':
          ensure  => absent,
          content => '#{tmpfile_content}',
        }
      PUPPET
    end

    it_behaves_like 'an idempotent resource'

    describe file('/etc/tmpfiles.d/acceptance.conf') do
      it { is_expected.not_to exist }
    end
  end
end
