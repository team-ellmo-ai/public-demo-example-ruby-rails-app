# -*- encoding: utf-8 -*-
# stub: ellmo-ai-rails 0.3.0 ruby lib

Gem::Specification.new do |s|
  s.name = "ellmo-ai-rails".freeze
  s.version = "0.3.0"

  s.required_rubygems_version = Gem::Requirement.new(">= 0".freeze) if s.respond_to? :required_rubygems_version=
  s.metadata = { "rubygems_mfa_required" => "true" } if s.respond_to? :metadata=
  s.require_paths = ["lib".freeze]
  s.authors = ["eLLMo AI".freeze]
  s.date = "1980-01-02"
  s.description = "Rack middleware and Rails helpers that put eLLMo AI's structured data and semantic HTML into the HTML your app serves, cached, and report page views in the background.".freeze
  s.files = ["CHANGELOG.md".freeze, "LICENSE".freeze, "README.md".freeze, "lib/ellmo-ai-rails.rb".freeze, "lib/ellmo_ai.rb".freeze, "lib/ellmo_ai/client_access.rb".freeze, "lib/ellmo_ai/configuration.rb".freeze, "lib/ellmo_ai/content_store.rb".freeze, "lib/ellmo_ai/helpers.rb".freeze, "lib/ellmo_ai/http.rb".freeze, "lib/ellmo_ai/injector.rb".freeze, "lib/ellmo_ai/json_ld_cleanup.rb".freeze, "lib/ellmo_ai/middleware.rb".freeze, "lib/ellmo_ai/railtie.rb".freeze, "lib/ellmo_ai/version.rb".freeze, "lib/ellmo_ai/visit_reporter.rb".freeze, "lib/ellmo_ai/visitor.rb".freeze, "lib/generators/ellmo/install/install_generator.rb".freeze, "lib/generators/ellmo/install/templates/ellmo.rb.tt".freeze]
  s.homepage = "https://www.tryellmo.ai?utm_source=gem&utm_medium=package&utm_campaign=ellmo-ai-rails".freeze
  s.licenses = ["Nonstandard".freeze]
  s.required_ruby_version = Gem::Requirement.new(">= 3.2".freeze)
  s.rubygems_version = "3.0.3.1".freeze
  s.summary = "Add eLLMo AI's content (structured data and semantic HTML) to your Rails pages".freeze

  if s.respond_to? :specification_version then
    s.specification_version = 4

    if Gem::Version.new(Gem::VERSION) >= Gem::Version.new('1.2.0') then
      s.add_runtime_dependency(%q<rack>.freeze, [">= 2.2", "< 4"])
      s.add_runtime_dependency(%q<logger>.freeze, [">= 1.4", "< 2"])
    else
      s.add_dependency(%q<rack>.freeze, [">= 2.2", "< 4"])
      s.add_dependency(%q<logger>.freeze, [">= 1.4", "< 2"])
    end
  else
    s.add_dependency(%q<rack>.freeze, [">= 2.2", "< 4"])
    s.add_dependency(%q<logger>.freeze, [">= 1.4", "< 2"])
  end
end

