source 'https://rubygems.org'

# You may use http://rbenv.org/ or https://rvm.io/ to install and use this version
ruby ">= 2.6.10"

# Exclude problematic versions of cocoapods and activesupport that causes build failures.
#
# React Native 0.85 needs CocoaPods >= 1.16: older versions derive the module
# name from `header_dir`, so React-RuntimeCore and React-jsitooling both emit
# `module react_runtime` (build error: "Redefinition of module").
gem 'cocoapods', '>= 1.16', '< 2.0'
gem 'activesupport', '>= 6.1.7.5', '!= 7.1.0'
gem 'xcodeproj', '>= 1.26.0', '< 2.0'
gem 'concurrent-ruby', '>= 1.1', '< 2.0'

# Ruby 3.4.0 has removed some libraries from the standard library.
gem 'bigdecimal'
gem 'logger'
gem 'benchmark'
gem 'mutex_m'
gem 'nkf'
