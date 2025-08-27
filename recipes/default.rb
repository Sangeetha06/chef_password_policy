# Enforce password expiration and warning
execute 'Set password expiration policy' do
  command 'chage --maxdays 90 --warndays 7 root'
  only_if { ::File.exist?('/usr/bin/chage') }
end

# Update login.defs for password aging policies
ruby_block 'Update login.defs for PASS_MAX_DAYS and PASS_MIN_LEN' do
  block do
    file = Chef::Util::FileEdit.new('/etc/login.defs')
    file.search_file_replace_line(/^PASS_MAX_DAYS/, 'PASS_MAX_DAYS   90')
    file.search_file_replace_line(/^PASS_MIN_LEN/, 'PASS_MIN_LEN    12')
    file.write
  end
end

# Enforce password history using PAM (pam_unix.so)
ruby_block 'Enforce password history' do
  block do
    pam_file = '/etc/pam.d/common-password'
    text = 'password [success=1 default=ignore] pam_unix.so obscure sha512 remember=5'
    lines = ::File.readlines(pam_file)

    unless lines.any? { |l| l.include?('pam_unix.so') && l.include?('remember=') }
      ::File.open(pam_file, 'a') { |f| f.puts(text) }
    end
  end
end
#
# Cookbook:: password_policy
# Recipe:: default
#
# Copyright:: 2025, The Authors, All Rights Reserved.
