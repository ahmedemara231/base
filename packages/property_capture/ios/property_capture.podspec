Pod::Spec.new do |s|
  s.name = 'property_capture'
  s.version = '0.1.0'
  s.summary = 'Synchronized private AR capture for Sokoun.'
  s.description = 'Single ARKit camera owner and atomic RGB capture metadata.'
  s.homepage = 'https://sokoun.app'
  s.license = { :type => 'Proprietary' }
  s.author = { 'Sokoun' => 'engineering@sokoun.app' }
  s.source = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'
  s.frameworks = 'ARKit', 'AVFoundation', 'CoreImage', 'CryptoKit'
  s.swift_version = '5.0'
end
