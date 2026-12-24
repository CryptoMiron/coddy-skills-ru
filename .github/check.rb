# frozen_string_literal: true

require 'json'
require 'yaml'
require 'digest'

slug = 'coddy-skills-ru'
base = "plugins/#{slug}/skills"
expected = File.readlines('.github/package-files.txt', chomp: true)
actual = Dir.glob('**/*', File::FNM_DOTMATCH).reject do |path|
  next true if path == '.git' || path.start_with?('.git/')
  abort "Символьная ссылка: #{path}" if File.symlink?(path)
  File.directory?(path)
end
extra = actual - expected
missing = expected - actual
abort "Лишние файлы: #{extra.join(', ')}" unless extra.empty?
abort "Отсутствуют: #{missing.join(', ')}" unless missing.empty?

market = JSON.parse(File.read('.agents/plugins/marketplace.json'))
plugin = market.fetch('plugins').fetch(0)
version = plugin.fetch('version')
abort 'Неверный плагин' unless market['plugins'].size == 1 && market['name'] == slug &&
                              plugin['name'] == slug && plugin['source'] == "./plugins/#{slug}"
abort 'Неверная версия' unless version.match?(/\A(?:0|[1-9]\d*)(?:\.(?:0|[1-9]\d*)){2}(?:-rc\.[1-9]\d*)?\z/)
if ENV['GITHUB_REF_TYPE'] == 'tag'
  abort 'Тег не соответствует версии' unless ENV['GITHUB_REF_NAME'] == "v#{version}"
end

license = File.read('LICENSE')
notices = "Copyright (c) 2026 Matt Pocock\nCopyright (c) 2026 Coddy Skills RU contributors\n"
abort 'Уведомления MIT' unless license.include?(notices)
abort 'Текст MIT изменён' unless Digest::SHA256.hexdigest(license.sub(notices, '')) == '6f202f8bd568cd730dbb2b0d1f8e243bc74c2fa1f64dbce9b2c7ea08bd5c9fd7'
readme = File.read('README.md')
abort 'Версия README' unless readme.include?("`#{version}`")
entries = Dir.glob("#{base}/*/SKILL.md")
abort 'Ожидалось 39 навыков и команд' unless entries.size == 39
profile = File.read("#{base}/using-agent-skills/references/config/AGENTS.md.example")
abort 'Проверьте AGENTS.md.example и README' unless profile.include?('using-agent-skills') &&
                                              readme.include?("```markdown\n#{profile}```")
%w[retro writing-for-agents adapt-skill].each do |name|
  abort "Нет навыка: #{name}" unless entries.include?("#{base}/#{name}/SKILL.md")
end
abort 'Нет справки adapt-skill' unless File.file?("#{base}/adapt-skill/references/validation.md")
entries.each do |path|
  dir = File.dirname(path)
  header = File.read(path).match(/\A---\n(.+?)\n---\n/m) or abort "Нет заголовка: #{path}"
  data = YAML.safe_load(header[1])
  description = data.fetch('description')
  abort "Имя: #{path}" unless data['name'] == File.basename(dir)
  abort "Описание: #{path}" unless description.size.between?(1, 160) && description.match?(/[а-яё]/i)
  abort "Версия: #{path}" unless data.dig('metadata', 'version') == version
  abort "Нет ссылки: #{path}" unless readme.include?("](#{path})")
  abort "Лицензия: #{path}" unless File.read("#{dir}/references/LICENSE.txt") == license
end

agents = "#{base}/using-agent-skills/references/coddy-skills-ru-agents"
roles = {
  'accessibility-auditor' => 'a11y', 'web-performance-auditor' => 'webperf',
  'code-reviewer' => 'ship', 'security-auditor' => 'ship', 'test-engineer' => 'ship'
}
abort 'Состав субагентов' unless Dir.children(agents).sort == roles.keys.map { |name| "#{name}.md" }.sort
roles.each do |name, command|
  text = File.read("#{agents}/#{name}.md")
  header = text.match(/\A---\n(.+?)\n---\n/m) or abort "Нет заголовка: #{name}"
  data = YAML.safe_load(header[1])
  abort "Поля: #{name}" unless data.keys.sort == %w[description name permission_mode tools] && data['name'] == name
  abort "Права: #{name}" unless data['permission_mode'] == 'ask' && data['tools'] == %w[read grep glob print_tree keep_result]
  abort "Описание: #{name}" unless data['description'].match?(/\A[^\n]{1,200}\z/) && data['description'].include?("/#{command}")
  abort "Версия: #{name}" unless text.include?("Coddy Skills RU #{version} ·")
  abort "Команда: #{name}" unless File.read("#{base}/#{command}/SKILL.md").include?("`#{name}`")
  if command == 'ship'
    abort "Профиль: #{name}" unless text.end_with?(File.read("#{base}/ship/references/profiles/#{name}.md"))
  end
end

actual.each do |path|
  next if path == '.github/social-preview.png'
  text = File.read(path)
  abort "Локальные данные: #{path}" if text.match?(%r{/(?:home|Users)/[^/\s]+/|-----BEGIN (?:\w+ )?PRIVATE KEY-----})
  next unless path.end_with?('.md')
  text.scan(/\]\(([^)]+)\)/).flatten.each do |link|
    next if link.start_with?('https://', 'http://', '#')
    target = File.expand_path(link.split('#').first, File.dirname(path))
    abort "Ссылка: #{path} → #{link}" unless target.start_with?(Dir.pwd + '/') && File.file?(target)
  end
end
puts "#{slug} #{version}: #{entries.size} навыков и команд, #{actual.size} файлов"
