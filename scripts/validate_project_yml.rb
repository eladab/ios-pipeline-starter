#!/usr/bin/env ruby
# frozen_string_literal: true

require "yaml"

spec = YAML.load_file(File.expand_path("../project.yml", __dir__))
abort "project name" unless spec["name"] == "PipelineStarter"

targets = spec.fetch("targets")
%w[PipelineStarter PipelineStarterTests PipelineStarterUITests].each do |name|
  abort "missing target #{name}" unless targets.key?(name)
end

app_bundle = targets["PipelineStarter"].dig("settings", "base", "PRODUCT_BUNDLE_IDENTIFIER")
abort "app bundle id must be $(APP_BUNDLE_IDENTIFIER)" unless app_bundle == "$(APP_BUNDLE_IDENTIFIER)"

test_bundle = targets["PipelineStarterTests"].dig("settings", "base", "PRODUCT_BUNDLE_IDENTIFIER")
abort "unit test bundle id" unless test_bundle == "$(APP_BUNDLE_IDENTIFIER).tests"

ui_bundle = targets["PipelineStarterUITests"].dig("settings", "base", "PRODUCT_BUNDLE_IDENTIFIER")
abort "ui test bundle id" unless ui_bundle == "$(APP_BUNDLE_IDENTIFIER).uitests"

deployment = spec.dig("options", "deploymentTarget", "iOS")
abort "deployment target" unless deployment == "17.0"

scheme_targets = spec.dig("schemes", "PipelineStarter", "test", "targets") || []
names = scheme_targets.map { |item| item.is_a?(Hash) ? item["name"] : item }
abort "scheme is missing unit tests" unless names.include?("PipelineStarterTests")
abort "scheme is missing UI tests" unless names.include?("PipelineStarterUITests")

text = File.read(File.expand_path("../project.yml", __dir__))
abort "project.yml must not hardcode a team id" if text.match?(/DEVELOPMENT_TEAM\s*:/)
abort "project.yml must not hardcode the placeholder bundle id" if text.include?("com.eladab.pipelinestarter")

puts "project.yml structure ok"
