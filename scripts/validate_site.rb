#!/usr/bin/env ruby
# frozen_string_literal: true

require "cgi"
require "yaml"
require "date"
require "time"
require "json"
require "zlib"

ROOT = File.expand_path("..", __dir__)
SITE = File.join(ROOT, "_site")

LEGACY_POSTS = {
  "2019-12-28-i-hop" => "/blog/2019/12/28/i-hop.html",
  "2020-01-12-weather-pre" => "/blog/2020/01/12/weather-pre.html",
  "2020-01-17-makefile-semver" => "/blog/2020/01/17/makefile-semver.html",
  "2020-01-18-manage-struct" => "/blog/2020/01/18/manage-struct.html",
  "2020-01-18-post-commit-semver" => "/blog/2020/01/18/post-commit-semver.html",
  "2020-01-25-debezium" => "/blog/2020/01/25/debezium.html",
  "2020-02-01-team-slack" => "/blog/2020/02/01/team-slack.html",
  "2020-02-15-compose-kafka" => "/blog/2020/02/15/compose-kafka.html",
  "2020-02-22-pt1-k8s-dashboard" => "/blog/2020/02/22/pt1-k8s-dashboard.html",
  "2020-02-22-pt2-k8s-dashboard" => "/blog/2020/02/22/pt2-k8s-dashboard.html",
  "2020-02-26-kubeless" => "/blog/2020/02/26/kubeless.html",
  "2020-03-01-kotlinconsumer" => "/blog/2020/03/01/kotlinconsumer.html",
  "2020-03-04-avro-schema" => "/blog/2020/03/04/avro-schema.html"
}.freeze

REQUIRED_ROUTES = [
  "/index.html",
  "/llms.txt",
  "/blog/index.html",
  "/art/index.html",
  "/paintings/index.html",
  "/projects/index.html",
  "/kit/index.html",
  "/hexpad/index.html",
  "/about/index.html",
  "/reasoning-machines/index.html",
  "/llms-full.txt",
  "/full-llms.txt",
  "/feed.xml"
].freeze

LLMS_REQUIRED_SITE_ROUTES = [
  "/",
  "/blog/",
  "/art/",
  "/paintings/",
  "/projects/",
  "/kit/",
  "/hexpad/",
  "/about/",
  "/reasoning-machines/",
  "/llms-full.txt",
  "/full-llms.txt",
  "/feed.xml"
].freeze

LLMS_LATEST_POST_LIMIT = 5
HOME_LATEST_POST_LIMIT = 5
POST_CATEGORIES = %w[
  ai
  engineering
  technology
  human-performance
  philosophy
  teams
  science
  life
].freeze
SOCIAL_WIDTH = 1200
SOCIAL_HEIGHT = 630
SOCIAL_DESCRIPTION_LIMIT = 500
PNG_SIGNATURE = "\x89PNG\r\n\x1A\n".b

ALLOWED_WORKFLOWS = [
  "auto-assign.yml",
  "update-projects.yml"
].freeze

HIDDEN_DRAFT_SLUGS = %w[
  zen-team
  walled-garden
  right-problem
  prog-dev-eng
].freeze

SOURCE_PATHS = [
  "index.md",
  "llms.txt",
  "projects.md",
  "about.md"
].freeze

SOURCE_GLOBS = [
  "_posts/*.md",
  "blog/**/*.md",
  "paintings/**/*.md"
].freeze

def fail_with(message)
  warn "validate_site: #{message}"
  exit 1
end

def assert_file(path)
  return if File.file?(path)

  fail_with("missing file: #{path.delete_prefix("#{ROOT}/")}")
end

def assert_post_permalink(post_id, route)
  return if File.file?(site_path(route))

  fail_with("#{post_id} missing rendered permalink: #{route}")
end

def site_path(url)
  File.join(SITE, url.delete_prefix("/"))
end

def source_files
  explicit_paths = SOURCE_PATHS.map { |path| File.join(ROOT, path) }
  glob_paths = SOURCE_GLOBS.flat_map { |glob| Dir.glob(File.join(ROOT, glob)) }

  (explicit_paths + glob_paths).uniq
end

def post_sources
  Dir.glob(File.join(ROOT, "_posts", "*.md")).sort
end

def front_matter(path)
  text = File.read(path)
  match = text.match(/\A---\n(.*?)\n---\n/m)
  fail_with("missing front matter: #{path.delete_prefix("#{ROOT}/")}") unless match

  YAML.safe_load(match[1], permitted_classes: [Date, Time], aliases: false) || {}
end

def site_config
  @site_config ||= YAML.safe_load(File.read(File.join(ROOT, "_config.yml")), aliases: false) || {}
end

def relative_site_url(route)
  baseurl = site_config["baseurl"].to_s
  baseurl = "/#{baseurl}" unless baseurl.empty? || baseurl.start_with?("/")
  "#{baseurl.delete_suffix("/")}#{route}"
end

def site_base_url
  url = site_config["url"].to_s.delete_suffix("/")
  fail_with("_config.yml missing url") if url.empty?
  "#{url}#{relative_site_url("")}"
end

def absolute_site_url(route)
  route = "/#{route}" unless route.start_with?("/")
  "#{site_base_url}#{route}"
end

def post_time(post_id, value)
  fail_with("#{post_id} missing required date front matter") unless value

  case value
  when Time
    value.getlocal
  when Date
    Time.new(value.year, value.month, value.day)
  else
    Time.parse(value.to_s).getlocal
  end
rescue ArgumentError
  fail_with("#{post_id} has invalid date front matter")
end

def post_slug(path)
  post_id = File.basename(path, ".md")
  match = post_id.match(/\A\d{4}-\d{2}-\d{2}-(.+)\z/)
  fail_with("invalid post filename: _posts/#{File.basename(path)}") unless match

  match[1]
end

def social_default_path
  File.join(ROOT, "assets", "images", "social", "default.png")
end

def social_post_path(card_id)
  File.join(ROOT, "assets", "images", "social", "posts", "#{card_id}.png")
end

def png_chunks(path)
  chunks = []
  File.open(path, "rb") do |file|
    return nil unless file.read(8) == PNG_SIGNATURE

    until file.eof?
      length_bytes = file.read(4)
      break if length_bytes.nil? || length_bytes.bytesize < 4

      length = length_bytes.unpack1("N")
      type = file.read(4)
      data = file.read(length)
      file.read(4)
      break if type.nil? || data.nil? || data.bytesize < length

      chunks << [type, data]
      break if type == "IEND"
    end
  end
  chunks
end

def png_dimensions(chunks)
  chunk = chunks.find { |type, _data| type == "IHDR" }
  return nil unless chunk && chunk[1].bytesize >= 8

  chunk[1].unpack("NN")
end

def split_png_text(data)
  index = data.index("\0".b)
  return [data, "".b] unless index

  [data.byteslice(0, index), data.byteslice((index + 1)..-1)]
end

def png_utf8(value)
  value.force_encoding("UTF-8")
  return value if value.valid_encoding?

  nil
end

def png_title(chunks)
  marker = "Title\0".b
  text_chunk = chunks.find { |type, data| type == "tEXt" && data.start_with?(marker) }
  if text_chunk
    value = text_chunk[1].byteslice(marker.bytesize..-1)
    return value.force_encoding("ISO-8859-1").encode("UTF-8")
  end

  itxt = chunks.find { |type, data| type == "iTXt" && data.start_with?(marker) }
  return nil unless itxt

  rest = itxt[1].byteslice(marker.bytesize..-1)
  return nil if rest.nil? || rest.bytesize < 2

  compressed = rest.getbyte(0) == 1
  _language, after_language = split_png_text(rest.byteslice(2..-1) || "".b)
  _translated, text = split_png_text(after_language || "".b)
  text = Zlib.inflate(text) if compressed && text
  png_utf8(text || "".b)
end

def assert_social_card(path, title)
  relative = path.delete_prefix("#{ROOT}/")
  unless File.file?(path)
    fail_with("missing social card: #{relative} (run python3 scripts/generate_social_cards.py)")
  end

  chunks = png_chunks(path)
  fail_with("#{relative} is not a PNG social card") unless chunks

  width, height = png_dimensions(chunks)
  unless [width, height] == [SOCIAL_WIDTH, SOCIAL_HEIGHT]
    fail_with("#{relative} must be #{SOCIAL_WIDTH}x#{SOCIAL_HEIGHT}")
  end

  card_title = png_title(chunks)
  return if card_title == title

  fail_with("#{relative} card title is #{card_title.inspect}, expected #{title.inspect}")
end

def meta_content(html, attribute, name)
  html[/<meta\s+#{attribute}="#{Regexp.escape(name)}"\s+content="([^"]*)"/, 1]
end

def decoded_meta(html, attribute, name)
  value = meta_content(html, attribute, name)
  return nil if value.nil?

  CGI.unescapeHTML(value)
end

def assert_absolute_url(label, value)
  fail_with("#{label} missing absolute URL") if value.nil? || value.empty?
  return if value == "#{site_base_url}/" || value.start_with?("#{site_base_url}/")

  fail_with("#{label} is not an absolute site URL: #{value}")
end

def assert_social_tags(html, label, type:, image:, title: nil)
  og_title = decoded_meta(html, "property", "og:title")
  description = decoded_meta(html, "property", "og:description")
  og_url = meta_content(html, "property", "og:url")
  canonical = html[/rel="canonical"\s+href="([^"]+)"/, 1]
  og_type = meta_content(html, "property", "og:type")
  og_image = meta_content(html, "property", "og:image")
  width = meta_content(html, "property", "og:image:width")
  height = meta_content(html, "property", "og:image:height")
  card = meta_content(html, "name", "twitter:card")
  twitter_image = meta_content(html, "name", "twitter:image")

  fail_with("#{label} missing og:title") if og_title.nil? || og_title.strip.empty?
  fail_with("#{label} og:title is #{og_title.inspect}, expected #{title.inspect}") if title && og_title != title
  fail_with("#{label} missing og:description") if description.nil? || description.strip.empty?
  if description.length > SOCIAL_DESCRIPTION_LIMIT
    fail_with("#{label} og:description is longer than #{SOCIAL_DESCRIPTION_LIMIT} characters")
  end
  fail_with("#{label} og:type is #{og_type.inspect}, expected #{type.inspect}") unless og_type == type
  fail_with("#{label} og:image is #{og_image.inspect}, expected #{image}") unless og_image == image
  fail_with("#{label} og:image:width is #{width.inspect}") unless width == SOCIAL_WIDTH.to_s
  fail_with("#{label} og:image:height is #{height.inspect}") unless height == SOCIAL_HEIGHT.to_s
  fail_with("#{label} twitter:card is #{card.inspect}") unless card == "summary_large_image"
  fail_with("#{label} twitter:image does not match og:image") unless twitter_image == og_image
  assert_absolute_url("#{label} og:url", og_url)
  fail_with("#{label} canonical does not match og:url") unless canonical == og_url
  fail_with("#{label} must not set twitter:site") if html.include?('name="twitter:site"')
  fail_with("#{label} must not set twitter:creator") if html.include?('name="twitter:creator"')

  [og_title, description, og_url]
end

def assert_post_category(post_id, metadata)
  category = metadata["category"]
  return if POST_CATEGORIES.include?(category)

  if category.nil? || category == ""
    fail_with("#{post_id} missing required category front matter")
  else
    fail_with("#{post_id} has unknown category #{category.inspect}")
  end
end

def assert_post_front_matter(post_id, metadata)
  fail_with("#{post_id} missing required layout front matter") unless metadata.key?("layout")
  fail_with("#{post_id} must use post layout") unless metadata["layout"] == "post"
  fail_with("#{post_id} missing required title front matter") if metadata["title"].to_s.strip.empty?
  fail_with("#{post_id} missing required date front matter") unless metadata.key?("date")
  assert_post_category(post_id, metadata)
end

def post_records
  @post_records ||= post_sources.map do |source_path|
    post_id = File.basename(source_path, ".md")
    metadata = front_matter(source_path)
    assert_post_front_matter(post_id, metadata)
    date = post_time(post_id, metadata["date"])

    {
      id: post_id,
      path: source_path,
      metadata: metadata,
      date: date,
      route: "/blog/#{date.strftime("%Y/%m/%d")}/#{post_slug(source_path)}.html"
    }
  end
end

def site_build_time
  @site_build_time ||= begin
    # Jekyll's feed reports site.time, including the clock used to exclude future posts.
    feed_header = File.read(site_path("/feed.xml")).split("<item>", 2).first
    Time.rfc2822(feed_header[%r{<lastBuildDate>([^<]+)</lastBuildDate>}, 1].to_s)
  rescue ArgumentError
    fail_with("feed.xml missing valid site build time")
  end
end

def published_post_records
  @published_post_records ||= post_records.select do |post|
    post[:metadata].fetch("published", true) && post[:date].to_i <= site_build_time.to_i
  end.sort_by { |post| [post[:date], post[:path]] }.reverse
end

def html_attribute(attributes, name)
  value = attributes[/\s#{Regexp.escape(name)}="([^"]*)"/, 1]
  CGI.unescapeHTML(value) if value
end

def class_regions(html, tag, class_name)
  class_pattern = Regexp.escape(class_name)
  html.scan(%r{<#{tag}\b([^>]*\bclass="(?:[^"]*\s)?#{class_pattern}(?:\s[^"]*)?"[^>]*)>(.*?)</#{tag}>}m)
end

def assert_post_summary(html, post, label)
  time_tag = html[%r{<time\b([^>]*)>}, 1].to_s
  timestamp = html_attribute(time_tag, "datetime")
  begin
    rendered_date = Time.iso8601(timestamp.to_s)
  rescue ArgumentError
    fail_with("#{label} missing a valid publication timestamp")
  end
  fail_with("#{label} has the wrong publication timestamp") unless rendered_date.to_i == post[:date].to_i

  category = post[:metadata]["category"]
  expected_label = category == "ai" ? "AI" : category.split("-").map(&:capitalize).join(" ")
  topics = class_regions(html, "span", "category-label").map { |_attrs, body| CGI.unescapeHTML(body.strip) }
  fail_with("#{label} must show the plain topic #{expected_label.inspect}") unless topics == [expected_label]
end

def project_urls
  text = File.read(File.join(ROOT, "projects.md"))
  href_urls = text.scan(%r{href="(https://[^"]+)"}).flatten
  markdown_urls = markdown_links(text).select { |url| url.start_with?("https://") }

  (href_urls + markdown_urls).sort.uniq
end

def markdown_links(text)
  text.scan(/\[[^\]]+\]\(([^)\s]+)\)/).flatten
end

def required_llms_urls
  site_urls = LLMS_REQUIRED_SITE_ROUTES.map { |route| absolute_site_url(route) }
  post_urls = published_post_records.first(LLMS_LATEST_POST_LIMIT).map { |post| absolute_site_url(post[:route]) }

  (site_urls + post_urls + project_urls).uniq
end

def assert_llms_txt_current
  source_path = File.join(ROOT, "llms.txt")
  output_path = site_path("/llms.txt")
  assert_file(source_path)
  assert_file(output_path)

  source_text = File.read(source_path)
  fail_with("llms.txt must start with an H1 title") unless source_text.start_with?("# ")
  fail_with("llms.txt missing blockquote summary") unless source_text.match?(/^>\s+\S/)
  fail_with("llms.txt missing at least one H2 section") unless source_text.match?(/^##\s+\S/)
  fail_with("generated llms.txt does not match source llms.txt") unless File.read(output_path) == source_text

  links = markdown_links(source_text)
  required_llms_urls.each do |url|
    next if links.include?(url)

    fail_with("llms.txt missing required link: #{url}")
  end
end

fail_with("_site is missing; run bundle exec jekyll build first") unless Dir.exist?(SITE)

REQUIRED_ROUTES.each do |route|
  assert_file(site_path(route))
end

assert_social_card(social_default_path, site_config["title"].to_s)

published_post_records.each do |post|
  post_id, metadata, route = post.values_at(:id, :metadata, :route)
  assert_post_permalink(post_id, route)
  assert_social_card(social_post_path(post_id), metadata["title"].to_s)

  html = File.read(site_path(route))
  _og_title, description, og_url = assert_social_tags(
    html,
    post_id,
    type: "article",
    image: absolute_site_url("/assets/images/social/posts/#{post_id}.png"),
    title: metadata["title"].to_s
  )
  site_description = site_config["description"].to_s.strip
  if !site_description.empty? && description == site_description
    fail_with("#{post_id} og:description still uses the site-wide description")
  end

  published = meta_content(html, "property", "article:published_time")
  expected_date = post_time(post_id, metadata["date"]).strftime("%Y-%m-%d")
  if published.nil? || !published.include?(expected_date)
    fail_with("#{post_id} missing article:published_time for #{expected_date}")
  end
  expected_url = absolute_site_url(route)
  fail_with("#{post_id} og:url is #{og_url}, expected #{expected_url}") unless og_url == expected_url

  header = class_regions(html, "header", "post-header").dig(0, 1)
  fail_with("#{post_id} missing post header") unless header
  assert_post_summary(header, post, post_id)
end

expected_cards = post_sources.map { |source_path| "#{File.basename(source_path, ".md")}.png" }
Dir.glob(File.join(ROOT, "assets", "images", "social", "posts", "*.png")).each do |path|
  name = File.basename(path)
  next if expected_cards.include?(name)

  fail_with("orphan social card: assets/images/social/posts/#{name}")
end

home_html = File.read(site_path("/index.html"))
_home_title, home_description, _home_url = assert_social_tags(
  home_html,
  "home",
  type: "website",
  image: absolute_site_url("/assets/images/social/default.png"),
  title: site_config["title"].to_s
)
site_description = site_config["description"].to_s.strip
if !site_description.empty? && home_description != site_description
  fail_with("home og:description is #{home_description.inspect}")
end
fail_with("home must not use article:published_time") if home_html.include?("article:published_time")

%w[
  /blog/index.html
  /art/index.html
  /paintings/index.html
  /projects/index.html
  /about/index.html
  /reasoning-machines/index.html
].each do |route|
  assert_social_tags(
    File.read(site_path(route)),
    route,
    type: "website",
    image: absolute_site_url("/assets/images/social/default.png")
  )
end

LEGACY_POSTS.each do |post_id, route|
  source_path = File.join(ROOT, "_posts", "#{post_id}.md")
  assert_file(source_path)
  assert_file(site_path(route))

  metadata = front_matter(source_path)
  fail_with("#{post_id} must use post layout") unless metadata["layout"] == "post"
  fail_with("#{post_id} must be marked archive") unless metadata["archive"] == true
  fail_with("#{post_id} missing date_source") unless metadata["date_source"]
  fail_with("#{post_id} missing title") unless metadata["title"]
  fail_with("#{post_id} missing date") unless metadata["date"]
end

assert_llms_txt_current

forbidden_sources = [
  File.join(ROOT, "params.json"),
  File.join(ROOT, "javascripts", "scale.fix.js"),
  File.join(ROOT, "stylesheets", "styles.css"),
  File.join(ROOT, "stylesheets", "pygment_trac.css")
]
forbidden_sources.each do |path|
  fail_with("forbidden source exists: #{path.delete_prefix("#{ROOT}/")}") if File.exist?(path)
end

forbidden_outputs = %w[
  /DESIGN.html
  /DESIGN.md
  /Gemfile
  /Gemfile.lock
  /metrics-worker
  /README.md
  /SECURITY.html
  /SECURITY.md
  /scripts/validate_site.rb
]
forbidden_outputs.each do |path|
  fail_with("forbidden generated output exists: #{path}") if File.exist?(site_path(path))
end

workflow_files = Dir.glob(File.join(ROOT, ".github", "workflows", "*")).map { |path| File.basename(path) }
unexpected_workflows = workflow_files - ALLOWED_WORKFLOWS
fail_with("unexpected GitHub Actions workflow exists: #{unexpected_workflows.first}") unless unexpected_workflows.empty?

scan_files = source_files + Dir.glob(File.join(SITE, "**", "*")).select { |path| File.file?(path) }
HIDDEN_DRAFT_SLUGS.each do |slug|
  offenders = scan_files.select { |path| File.read(path).include?(slug) }
  offenders.reject! { |path| path.include?("/docs/") }
  next if offenders.empty?

  fail_with("hidden draft slug #{slug.inspect} found in #{offenders.first.delete_prefix("#{ROOT}/")}")
end

def link_preview_script?
  File.file?(File.join(ROOT, "assets", "js", "link-previews.js"))
end

def parse_link_preview_json(html, route)
  match = html.match(%r{<script type="application/json" id="link-preview-data">(.*?)</script>}m)
  fail_with("#{route} link preview data is not parseable") unless match

  JSON.parse(match[1])
rescue JSON::ParserError
  fail_with("#{route} link preview data is invalid JSON")
end

def assert_link_previews
  return unless link_preview_script?

  fail_with("link preview script is empty") if File.read(File.join(ROOT, "assets", "js", "link-previews.js")).strip.empty?
  assert_file(site_path("/assets/js/link-previews.js"))
  assert_file(site_path("/assets/css/site.css"))

  css = File.read(site_path("/assets/css/site.css"))
  fail_with("site.css missing link preview styles") unless css.include?(".link-preview")
  fail_with("site.css missing reduced-motion link preview rule") unless css.include?(".link-preview { transition: none; }")

  x_path = File.join(ROOT, "_data", "x_posts.yml")
  x_posts = if File.file?(x_path)
    YAML.safe_load(File.read(x_path), permitted_classes: [Date, Time], aliases: false) || {}
  end

  published_post_records.each do |post|
    route = post[:route]
    html = File.read(site_path(route))
    fail_with("#{route} missing link preview data") unless html.include?('id="link-preview-data"')
    fail_with("#{route} missing link preview script") unless html.include?("/assets/js/link-previews.js")
    data = parse_link_preview_json(html, route)
    fail_with("#{route} link preview data is invalid JSON") unless data.is_a?(Hash)
    preview = data.dig("posts", route)
    fail_with("#{route} missing from link preview index") unless preview.is_a?(Hash)
    fail_with("#{route} preview missing title") if preview["title"].to_s.strip.empty?
    fail_with("#{route} preview missing date") if preview["date"].to_s.strip.empty?
    fail_with("#{route} preview missing excerpt") unless preview.key?("excerpt")
    next unless x_posts

    x_posts.each do |id, entry|
      x_preview = data.dig("x", id.to_s)
      fail_with("#{route} x preview missing status #{id}") unless x_preview.is_a?(Hash)
      fail_with("#{route} x preview #{id} text does not match source") unless x_preview["text"] == entry["text"].to_s
    end
  end
end

source_files.each do |path|
  text = File.read(path)

  text.scan(%r{(?:!\[[^\]]*\]\(|src=")(/assets/[^)"\s]+)}) do |match|
    asset_path = File.join(ROOT, match.first.delete_prefix("/"))
    assert_file(asset_path)
  end

  text.scan(%r{\]\((/blog/\d{4}/\d{2}/\d{2}/[^)#\s]+\.html)\)}) do |match|
    assert_file(site_path(match.first))
  end
end

assert_link_previews

HOME_PAINTINGS = [
  {
    "src" => "/assets/images/paintings/continuity-home.jpg",
    "title" => "Continuity of Complexity",
    "alt" => "Blue, white, and charcoal brushstrokes in Continuity of Complexity"
  },
  {
    "src" => "/assets/images/paintings/amoteofdust-home.jpg",
    "title" => "A Mote of Dust Suspended in a Sunbeam",
    "alt" => "A Mote of Dust Suspended in a Sunbeam"
  },
  {
    "src" => "/assets/images/paintings/thelightthatbeckons-home.jpg",
    "title" => "The Light That Beckons",
    "alt" => "The Light That Beckons"
  }
].freeze

JPEG_SOF_MARKERS = [0xC0, 0xC1, 0xC2, 0xC3, 0xC5, 0xC6, 0xC7, 0xC9, 0xCA, 0xCB, 0xCD, 0xCE, 0xCF].freeze

def jpeg_dimensions(data)
  index = 2
  while index < data.bytesize - 8
    unless data.getbyte(index) == 0xFF
      index += 1
      next
    end
    index += 1 while index < data.bytesize && data.getbyte(index) == 0xFF
    break if index >= data.bytesize

    marker = data.getbyte(index)
    index += 1
    next if marker == 0xD8 || marker == 0xD9
    break if index + 1 >= data.bytesize

    segment_length = data[index, 2].unpack1("n")
    if JPEG_SOF_MARKERS.include?(marker) && index + 7 < data.bytesize
      height, width = data[index + 3, 4].unpack("n2")
      return [width, height]
    end
    index += segment_length
  end
  nil
end

def webp_dimensions(data)
  index = 12
  while index + 8 <= data.bytesize
    tag = data[index, 4]
    size = data[index + 4, 4].unpack1("V")
    chunk = data[index + 8, size] || "".b
    if tag == "VP8X" && chunk.bytesize >= 10
      width = 1 + (chunk.getbyte(4) | (chunk.getbyte(5) << 8) | (chunk.getbyte(6) << 16))
      height = 1 + (chunk.getbyte(7) | (chunk.getbyte(8) << 8) | (chunk.getbyte(9) << 16))
      return [width, height]
    end
    if tag == "VP8 " && chunk.bytesize >= 10
      signature = [0x9D, 0x01, 0x2A].pack("C*")
      signature_at = chunk.index(signature)
      if signature_at && signature_at + 7 <= chunk.bytesize
        width = chunk[signature_at + 3, 2].unpack1("v") & 0x3FFF
        height = chunk[signature_at + 5, 2].unpack1("v") & 0x3FFF
        return [width, height]
      end
    end
    if tag == "VP8L" && chunk.bytesize >= 5
      byte0 = chunk.getbyte(1)
      byte1 = chunk.getbyte(2)
      byte2 = chunk.getbyte(3)
      byte3 = chunk.getbyte(4)
      width = 1 + (((byte1 & 0x3F) << 8) | byte0)
      height = 1 + (((byte3 & 0x0F) << 10) | (byte2 << 2) | ((byte1 & 0xC0) >> 6))
      return [width, height]
    end
    index += 8 + size + (size & 1)
  end
  nil
end

def image_dimensions(path)
  data = File.binread(path)
  return jpeg_dimensions(data) if data.start_with?("\xFF\xD8".b)
  return webp_dimensions(data) if data.start_with?("RIFF".b) && data.bytesize >= 12 && data[8, 4] == "WEBP"
  return png_dimensions(png_chunks(path)) if data.start_with?(PNG_SIGNATURE)

  nil
end

def assert_image_dimensions(url, width, height)
  path = File.join(ROOT, url.delete_prefix("/"))
  assert_file(path)
  actual = image_dimensions(path)
  return if actual == [width, height]

  fail_with("#{url} is #{actual.inspect}, expected #{width}x#{height}")
end

def hero_region(html, pattern, label)
  region = html[pattern]
  fail_with("#{label} region missing") unless region

  region
end

def static_markup(html)
  html.gsub(%r{<script\b[^>]*>.*?</script>}m, "").gsub(%r{<noscript\b[^>]*>.*?</noscript>}m, "")
end

def assert_parser_blocking_script(html, key, label)
  script = html.scan(%r{<script\b([^>]*)>(.*?)</script>}m).find { |_attrs, body| body.include?(key) }
  fail_with("#{label} missing parser-blocking script") unless script
  attrs = script[0]
  fail_with("#{label} script must not load from a URL") if attrs.include?("src")
  fail_with("#{label} script must not be deferred") if attrs.match?(/\b(?:defer|async|type)\b/)
end

def assert_home_hero(html)
  fail_with("home hero missing rotation key") unless html.include?("jamesonstone.homePainting")
  fail_with("home hero missing pageshow rotation") unless html.include?("pageshow") && html.include?("event.persisted")
  assert_parser_blocking_script(html, "jamesonstone.homePainting", "home hero")
  figure = hero_region(html, %r{<figure class="home-art">.*?</figure>}m, "home hero")
  write_at = figure.index("document.write")
  fallback_at = figure.index("<noscript")
  fail_with("home hero script must run before the fallback image") unless write_at && fallback_at && write_at < fallback_at
  fallback = hero_region(figure, %r{<noscript\b[^>]*>.*?</noscript>}m, "home hero fallback")
  fail_with("home hero fallback must keep Continuity of Complexity") unless fallback.include?("/assets/images/paintings/continuity-home.jpg") && fallback.include?(">Continuity of Complexity<")
  fail_with("home hero fallback alt is wrong") unless fallback.include?("Blue, white, and charcoal brushstrokes in Continuity of Complexity")
  fail_with("home hero fallback link label is wrong") unless fallback.include?('aria-label="Explore paintings: Continuity of Complexity"')
  fail_with("home hero has a static image outside noscript") if static_markup(figure).include?("<img")
  HOME_PAINTINGS.each do |painting|
    fail_with("home hero missing #{painting["title"]}") unless html.include?(painting["src"]) && html.include?(painting["alt"])
    assert_image_dimensions(painting["src"], 1100, 825)
  end
  %w[amoteofdust.jpg continuity.jpg thelightthatbeckons.jpg].each do |name|
    fail_with("home hero references gallery original #{name}") if html.include?("/assets/images/paintings/#{name}")
  end
end

def assert_home_latest_posts(html, posts)
  expected = posts.first(HOME_LATEST_POST_LIMIT)
  rows = html.scan(%r{<(article|ol)\b([^>]*)>(.*?)</\1>}m).flat_map do |tag, attrs, body|
    classes = html_attribute(attrs, "class").to_s.split
    if tag == "article" && classes.include?("home-featured")
      [[attrs, body]]
    elsif tag == "ol" && classes.include?("post-list--home")
      body.scan(%r{<li\b([^>]*)>(.*?)</li>}m)
    else
      []
    end
  end
  fail_with("home must show #{expected.size} recent posts") unless rows.size == expected.size

  rows.zip(expected).each_with_index do |((attrs, body), post), index|
    links = body.scan(%r{<h[13]\b[^>]*>\s*<a\b([^>]*)>}m).flatten
    routes = links.map { |link| html_attribute(link, "href") }
    unless routes == [relative_site_url(post[:route])]
      fail_with("home recent post #{index + 1} must link to #{post[:route]}")
    end

    featured = html_attribute(attrs, "class").to_s.split.include?("home-featured")
    fail_with("home must feature only its newest post") unless featured == index.zero?
    assert_post_summary(body, post, "home recent post #{index + 1}")
  end
end

def assert_blog_feature(html, posts)
  source = front_matter(File.join(ROOT, "blog", "index.md"))
  route = source["featured_post"]
  images = source["featured_images"]
  fail_with("blog feature must select a published post") unless posts.any? { |post| post[:route] == route }
  unless images.is_a?(Array) && images.size >= 2 && images.uniq == images &&
         images.all? { |image| image.is_a?(String) && image.start_with?("/assets/") }
    fail_with("blog feature must use distinct site images")
  end
  image_urls = images.map { |image| relative_site_url(image) }

  features = class_regions(html, "section", "blog-feature")
  fail_with("blog must render one static illustrated feature") unless features.size == 1
  links = features.first.last.scan(%r{<a\b([^>]*)>(.*?)</a>}m)
  unless links.size == 1 && html_attribute(links.first.first, "href") == relative_site_url(route)
    fail_with("blog feature must link to #{route}")
  end

  feature = links.first.last
  template = feature.match(%r{<template\b([^>]*)>\s*(<img\b[^>]*>)\s*</template>}m)
  unless template && html_attribute(template[1], "data-blog-feature-images").to_s.split(",") == image_urls
    fail_with("blog feature must list every rotation image in order")
  end
  image_tag = template[2]
  fallback = feature[%r{<noscript>\s*(<img\b[^>]*>)\s*</noscript>}m, 1]
  unless fallback == image_tag && html_attribute(image_tag, "src") == image_urls.first && html_attribute(image_tag, "alt")
    fail_with("blog feature must show #{images.first} with an alt attribute")
  end
  width = Integer(html_attribute(image_tag, "width"), exception: false)
  height = Integer(html_attribute(image_tag, "height"), exception: false)
  fail_with("blog feature image must declare its dimensions") unless width && height
  images.each do |image|
    assert_file(site_path(image))
    assert_image_dimensions(image, width, height)
  end
end

def assert_blog_archive(html, posts)
  years = class_regions(html, "section", "blog-year")
  expected_years = posts.group_by { |post| post[:date].strftime("%Y") }.to_a
  fail_with("blog archive must show each publication year") unless years.size == expected_years.size

  years.zip(expected_years).each do |((attrs, body), (year, expected_posts))|
    unless html_attribute(attrs, "aria-labelledby") == "blog-year-#{year}" &&
           body.match?(%r{<h2 id="blog-year-#{year}">#{year}</h2>})
      fail_with("blog archive year must be #{year}")
    end
    rows = class_regions(body, "a", "blog-post")
    actual_urls = rows.map { |row_attrs, _| html_attribute(row_attrs, "href") }
    expected_urls = expected_posts.map { |post| relative_site_url(post[:route]) }
    fail_with("blog archive #{year} must list every post in publication order") unless actual_urls == expected_urls

    rows.zip(expected_posts).each do |((_row_attrs, row), post)|
      assert_post_summary(row, post, "blog archive #{post[:route]}")
      next unless post[:metadata]["archive"] == true

      details = class_regions(row, "div", "blog-post__details").dig(0, 1)
      fail_with("blog archive #{post[:route]} missing archive provenance") unless details&.match?(/\bArchive\b/)
    end
  end
end

assert_home_latest_posts(static_markup(home_html), published_post_records)
home_source = File.join(ROOT, "index.md")
if File.file?(home_source) && File.read(home_source).include?("jamesonstone.homePainting")
  assert_home_hero(home_html)
end

blog_html = File.read(site_path("/blog/index.html"))
assert_blog_feature(blog_html, published_post_records)
assert_blog_archive(static_markup(blog_html), published_post_records)

puts "validate_site: ok"
