#!/usr/bin/env ruby
# frozen_string_literal: true

require "fileutils"
require "cgi"
require "json"
require "minitest/autorun"
require "open3"
require "time"
require "tmpdir"
require "yaml"
require "zlib"

REPO_ROOT = File.expand_path("..", __dir__)
VALIDATOR = File.join(REPO_ROOT, "scripts", "validate_site.rb")
FIXTURE_BUILD_TIME = Time.iso8601("2026-06-08T00:00:00-04:00")
FIXTURE_FEATURE_POST = "/blog/2026/06/07/new-post.html"
FIXTURE_FEATURE_IMAGE = "/assets/images/social/posts/2026-06-07-new-post.png"
FIXTURE_ALTERNATE_FEATURE_IMAGE = "/assets/images/social/blog-alternate.png"
FIXTURE_NEWEST_POST = "/blog/2026/06/07/another-post.html"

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

class ValidateSiteTest < Minitest::Test
  def test_valid_site_fixture_passes
    with_site_fixture do |root|
      stdout, stderr, status = run_validator(root)

      assert status.success?, stderr
      assert_includes stdout, "validate_site: ok"
    end
  end

  def test_missing_required_post_title_fails
    with_site_fixture do |root|
      write_post(
        root,
        "2026-06-07-new-post",
        <<~YAML
          layout: post
          date: 2026-06-07 12:00:00 -0400
        YAML
      )

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "2026-06-07-new-post missing required title front matter"
    end
  end

  def test_missing_category_fails
    with_site_fixture do |root|
      write_post(
        root,
        "2026-06-08-uncategorized",
        <<~YAML
          layout: post
          title: Uncategorized
          date: 2026-06-08 12:00:00 -0400
        YAML
      )

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "2026-06-08-uncategorized missing required category front matter"
    end
  end

  def test_unknown_category_fails
    with_site_fixture do |root|
      write_post(
        root,
        "2026-06-08-unknown-category",
        <<~YAML
          layout: post
          title: Unknown Category
          date: 2026-06-08 12:00:00 -0400
          category: cooking
        YAML
      )

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, '2026-06-08-unknown-category has unknown category "cooking"'
    end
  end

  def test_missing_rendered_permalink_fails
    with_site_fixture do |root|
      FileUtils.rm_f(File.join(root, "_site", "blog", "2026", "06", "07", "new-post.html"))

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "2026-06-07-new-post missing rendered permalink: /blog/2026/06/07/new-post.html"
    end
  end

  def test_invalid_post_filename_fails
    with_site_fixture do |root|
      write_post(
        root,
        "bad-filename",
        <<~YAML
          layout: post
          title: Bad Filename
          date: 2026-06-07 12:00:00 -0400
          category: engineering
        YAML
      )

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "invalid post filename: _posts/bad-filename.md"
    end
  end

  def test_allowed_projects_workflow_passes
    with_site_fixture do |root|
      workflow_dir = File.join(root, ".github", "workflows")
      FileUtils.mkdir_p(workflow_dir)
      File.write(File.join(workflow_dir, "update-projects.yml"), "name: Update projects page\n")

      stdout, stderr, status = run_validator(root)

      assert status.success?, stderr
      assert_includes stdout, "validate_site: ok"
    end
  end

  def test_allowed_auto_assign_workflow_passes
    with_site_fixture do |root|
      workflow_dir = File.join(root, ".github", "workflows")
      FileUtils.mkdir_p(workflow_dir)
      File.write(File.join(workflow_dir, "auto-assign.yml"), "name: Auto assign\n")

      stdout, stderr, status = run_validator(root)

      assert status.success?, stderr
      assert_includes stdout, "validate_site: ok"
    end
  end

  def test_custom_domain_cname_passes
    with_site_fixture do |root|
      File.write(File.join(root, "CNAME"), "jamesonstone.io\n")
      write_site_file(root, "CNAME", "jamesonstone.io\n")

      stdout, stderr, status = run_validator(root)

      assert status.success?, stderr
      assert_includes stdout, "validate_site: ok"
    end
  end

  def test_unexpected_workflow_fails
    with_site_fixture do |root|
      workflow_dir = File.join(root, ".github", "workflows")
      FileUtils.mkdir_p(workflow_dir)
      File.write(File.join(workflow_dir, "deploy.yml"), "name: Deploy\n")

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "unexpected GitHub Actions workflow exists: deploy.yml"
    end
  end

  def test_missing_llms_latest_post_link_fails
    with_site_fixture do |root|
      llms_path = File.join(root, "llms.txt")
      text = File.read(llms_path)
                 .gsub("https://jamesonstone.github.io/blog/2026/06/07/new-post.html", "https://example.com/missing-post")
      write_llms_text(root, text)

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "llms.txt missing required link: https://jamesonstone.github.io/blog/2026/06/07/new-post.html"
    end
  end

  def test_missing_llms_project_link_fails
    with_site_fixture do |root|
      File.write(
        File.join(root, "projects.md"),
        <<~HTML
          <ul class="project-list">
            <li><strong><a href="https://github.com/jamesonstone/new-tool">new-tool</a></strong>: New tool.</li>
          </ul>
        HTML
      )

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "llms.txt missing required link: https://github.com/jamesonstone/new-tool"
    end
  end

  def test_missing_llms_public_project_link_fails
    with_site_fixture do |root|
      File.write(
        File.join(root, "projects.md"),
        <<~HTML
          <ul class="project-list project-list--featured">
            <li><a href="https://scout.jamesonstone.io/">Scout</a></li>
          </ul>
        HTML
      )

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "llms.txt missing required link: https://scout.jamesonstone.io/"
    end
  end

  def test_missing_social_card_fails
    with_site_fixture do |root|
      FileUtils.rm_f(File.join(root, "assets", "images", "social", "posts", "2026-06-07-new-post.png"))

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "missing social card: assets/images/social/posts/2026-06-07-new-post.png"
    end
  end

  def test_stale_social_card_title_fails
    with_site_fixture do |root|
      write_card_png(File.join(root, "assets", "images", "social", "posts", "2026-06-07-new-post.png"), "Old Title")

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, 'card title is "Old Title"'
    end
  end

  def test_post_without_og_image_fails
    with_site_fixture do |root|
      write_site_file(
        root,
        "blog/2026/06/07/new-post.html",
        article_html("New Post", "/blog/2026/06/07/new-post.html", "2026-06-07", "2026-06-07-new-post").sub(
          %r{<meta property="og:image" content="[^"]+">\n},
          ""
        )
      )

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "2026-06-07-new-post og:image"
    end
  end

  def test_sitewide_post_description_fails
    with_site_fixture do |root|
      File.write(
        File.join(root, "_config.yml"),
        <<~YAML
          title: Jameson Stone
          url: "https://jamesonstone.github.io"
          baseurl: ""
          description: Shared site description.
        YAML
      )
      post_path = File.join(root, "_site", "blog", "2026", "06", "07", "new-post.html")
      html = File.read(post_path).sub(
        'content="Fixture description for New Post."',
        'content="Shared site description."'
      )
      File.write(post_path, html)

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "og:description still uses the site-wide description"
    end
  end

  def test_latin1_card_title_passes
    with_site_fixture do |root|
      write_post(
        root,
        "2019-01-01-cafe",
        <<~YAML
          layout: post
          title: Café
          category: engineering
          date: 2019-01-01 12:00:00 -0500
        YAML
      )
      write_editorial_pages(root)

      stdout, stderr, status = run_validator(root)

      assert status.success?, stderr
      assert_includes stdout, "validate_site: ok"
    end
  end

  def test_itxt_card_title_passes
    with_site_fixture do |root|
      title = "Model\u2019s Limits"
      post_id = "2019-01-02-model-limits"
      post_path = File.join(root, "_posts", "#{post_id}.md")
      FileUtils.mkdir_p(File.dirname(post_path))
      File.write(
        post_path,
        <<~MARKDOWN
          ---
          layout: post
          title: "#{title}"
          category: engineering
          date: 2019-01-02 12:00:00 -0500
          ---

          Body.
        MARKDOWN
      )
      route = "/blog/2019/01/02/model-limits.html"
      write_site_file(root, route.delete_prefix("/"), article_html(title, route, "2019-01-02", post_id))
      write_card_png(
        File.join(root, "assets", "images", "social", "posts", "#{post_id}.png"),
        title,
        chunk: :itxt
      )
      write_editorial_pages(root)

      stdout, stderr, status = run_validator(root)

      assert status.success?, stderr
      assert_includes stdout, "validate_site: ok"
    end
  end

  def test_link_preview_requires_data_on_posts
    with_site_fixture do |root|
      install_link_preview_assets(root)

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "#{FIXTURE_NEWEST_POST} missing link preview data"
    end
  end

  def test_link_preview_rejects_malformed_json_on_later_page
    with_site_fixture do |root|
      install_link_preview_assets(root)
      write_post_preview_html(root, preview_index(x_posts: {}))
      later_route = "blog/2020/01/12/weather-pre.html"
      path = File.join(root, "_site", later_route)
      html = File.read(path).sub(
        %r{<script type="application/json" id="link-preview-data">.*?</script>}m,
        "<script type=\"application/json\" id=\"link-preview-data\">\n{\n</script>"
      )
      File.write(path, html)

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "/blog/2020/01/12/weather-pre.html link preview data is invalid JSON"
    end
  end

  def test_link_preview_rejects_invalid_json
    with_site_fixture do |root|
      install_link_preview_assets(root)
      write_post_preview_html(root, "{")

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "link preview data is invalid JSON"
    end
  end

  def test_link_preview_rejects_missing_x_status
    with_site_fixture do |root|
      install_link_preview_assets(root)
      write_post_preview_html(root, preview_index(x_posts: {}))
      FileUtils.mkdir_p(File.join(root, "_data"))
      File.write(
        File.join(root, "_data", "x_posts.yml"),
        <<~YAML
          "1":
            text: "Captured post text."
        YAML
      )

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "x preview missing status 1"
    end
  end

  def test_link_preview_accepts_complete_index
    with_site_fixture do |root|
      install_link_preview_assets(root)
      write_post_preview_html(
        root,
        preview_index(x_posts: { "1" => { "text" => "Captured post text." } })
      )
      FileUtils.mkdir_p(File.join(root, "_data"))
      File.write(
        File.join(root, "_data", "x_posts.yml"),
        <<~YAML
          "1":
            text: "Captured post text."
        YAML
      )

      stdout, stderr, status = run_validator(root)

      assert status.success?, stderr
      assert_includes stdout, "validate_site: ok"
    end
  end

  def test_rotating_home_hero_requires_built_script
    with_site_fixture do |root|
      File.write(File.join(root, "index.md"), "jamesonstone.homePainting\n")

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "home hero missing rotation key"
    end
  end

  def test_rotating_home_hero_accepts_valid_assets
    with_site_fixture do |root|
      install_home_hero(root)

      stdout, stderr, status = run_validator(root)

      assert status.success?, stderr
      assert_includes stdout, "validate_site: ok"
    end
  end

  def test_rotating_home_hero_rejects_wrong_dimensions
    with_site_fixture do |root|
      install_home_hero(root, width: 1, height: 1)

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "/assets/images/paintings/continuity-home.jpg is [1, 1], expected 1100x825"
    end
  end

  def test_home_requires_later_same_day_post_first
    with_site_fixture do |root|
      path = File.join(root, "_site", "index.html")
      html = File.read(path).sub(FIXTURE_NEWEST_POST, FIXTURE_FEATURE_POST)
      File.write(path, html)

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "home recent post 1 must link to #{FIXTURE_NEWEST_POST}"
    end
  end

  def test_home_featured_article_must_precede_post_index
    with_site_fixture do |root|
      path = File.join(root, "_site", "index.html")
      html = File.read(path)
      reordered = html.sub(%r{(<article class="home-featured">.*?</article>)(<ol class="post-list--home home-more-posts".*?</ol>)}m, '\2\1')
      refute_equal html, reordered
      File.write(path, reordered)

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "home recent post 1 must link to #{FIXTURE_NEWEST_POST}"
    end
  end

  def test_public_lists_exclude_unpublished_posts_and_posts_scheduled_after_the_build
    with_site_fixture do |root|
      {
        "2026-06-09-scheduled" => "date: 2026-06-09 12:00:00 -0400\n",
        "2026-06-07-unpublished" => "date: 2026-06-07 23:00:00 -0400\npublished: false\n",
        "2026-06-07-null-publication" => "date: 2026-06-07 23:30:00 -0400\npublished:\n"
      }.each do |post_id, publication|
        File.write(
          File.join(root, "_posts", "#{post_id}.md"),
          "---\nlayout: post\ntitle: #{post_id}\ncategory: engineering\n#{publication}---\n\nBody.\n"
        )
      end

      stdout, stderr, status = run_validator(root)

      assert status.success?, stderr
      assert_includes stdout, "validate_site: ok"
    end
  end

  def test_archive_uses_build_time_zone_for_calendar_year
    previous_zone = ENV["TZ"]
    ENV["TZ"] = "UTC"
    with_site_fixture do |root|
      write_post(root, "2025-12-31-midnight-boundary", <<~YAML)
        layout: post
        title: Midnight Boundary
        category: engineering
        date: 2025-12-31 23:30:00 -0500
      YAML
      write_editorial_pages(root)
      route = "/blog/2026/01/01/midnight-boundary.html"
      llms = File.read(File.join(root, "llms.txt"))
      write_llms_text(root, "#{llms}\n- [Midnight Boundary](https://jamesonstone.github.io#{route})\n")

      stdout, stderr, status = run_validator(root)

      assert status.success?, stderr
      assert_includes stdout, "validate_site: ok"
    end
  ensure
    ENV["TZ"] = previous_zone
  end

  def test_blog_feature_requires_its_own_essay_link
    with_site_fixture do |root|
      path = File.join(root, "_site", "blog", "index.html")
      html = File.read(path).sub(FIXTURE_FEATURE_POST, FIXTURE_NEWEST_POST)
      File.write(path, html)

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "blog feature must link to #{FIXTURE_FEATURE_POST}"
    end
  end

  def test_blog_feature_requires_all_rotation_images_in_its_markup
    with_site_fixture do |root|
      path = File.join(root, "_site", "blog", "index.html")
      html = File.read(path).sub(",#{FIXTURE_ALTERNATE_FEATURE_IMAGE}", "")
      File.write(path, html)

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "blog feature must list every rotation image in order"
    end
  end

  def test_blog_archive_must_include_every_post
    with_site_fixture do |root|
      path = File.join(root, "_site", "blog", "index.html")
      html = File.read(path).sub(%r{<li><a class="blog-post" href="#{Regexp.escape(FIXTURE_NEWEST_POST)}">.*?</li>}m, "")
      File.write(path, html)

      _stdout, stderr, status = run_validator(root)

      refute status.success?
      assert_includes stderr, "blog archive 2026 must list every post in publication order"
    end
  end

  private

  def install_home_hero(root, width: 1100, height: 825)
    images = {
      "continuity-home.jpg" => "Blue, white, and charcoal brushstrokes in Continuity of Complexity",
      "amoteofdust-home.jpg" => "A Mote of Dust Suspended in a Sunbeam",
      "thelightthatbeckons-home.jpg" => "The Light That Beckons"
    }
    image_dir = File.join(root, "assets/images/paintings")
    FileUtils.mkdir_p(image_dir)
    payload = [8].pack("C") + [height, width].pack("n2") + [1, 1, 0x11, 0].pack("C*")
    segment = [payload.bytesize + 2].pack("n") + payload
    images.each_key do |name|
      File.binwrite(File.join(image_dir, name), "\xFF\xD8\xFF\xC0".b + segment + "\xFF\xD9".b)
    end

    File.write(File.join(root, "index.md"), "jamesonstone.homePainting\n")
    index = File.join(root, "_site/index.html")
    File.open(index, "a") do |file|
      file.puts <<~HTML
        <figure class="home-art">
          <script>
            var storageKey = "jamesonstone.homePainting";
            var paintings = #{images.transform_keys { |name| "/assets/images/paintings/#{name}" }.to_json};
            document.write("");
            window.addEventListener("pageshow", function (event) { if (event.persisted) {} });
          </script>
          <noscript>
            <img src="/assets/images/paintings/continuity-home.jpg" alt="#{images.fetch("continuity-home.jpg")}">
            <figcaption><a href="/paintings/" aria-label="Explore paintings: Continuity of Complexity">Continuity of Complexity</a></figcaption>
          </noscript>
        </figure>
      HTML
    end
  end

  def with_site_fixture
    Dir.mktmpdir("validate-site-test") do |root|
      build_site_fixture(root)
      yield root
    end
  end

  def build_site_fixture(root)
    FileUtils.mkdir_p(File.join(root, "scripts"))
    FileUtils.cp(VALIDATOR, File.join(root, "scripts", "validate_site.rb"))

    File.write(
      File.join(root, "_config.yml"),
      <<~YAML
        title: Jameson Stone
        url: "https://jamesonstone.github.io"
        baseurl: ""
      YAML
    )

    %w[index projects about].each do |name|
      File.write(File.join(root, "#{name}.md"), "#{name}\n")
    end

    {
      "index.html" => "Jameson Stone",
      "blog/index.html" => "Blog",
      "art/index.html" => "Art",
      "paintings/index.html" => "Paintings",
      "projects/index.html" => "Projects",
      "kit/index.html" => "Kit",
      "hexpad/index.html" => "HexPad",
      "about/index.html" => "About",
      "reasoning-machines/index.html" => "Reasoning Machines"
    }.each do |route, title|
      write_site_file(root, route, website_html(title))
    end
    write_card_png(File.join(root, "assets", "images", "social", "default.png"), "Jameson Stone")

    %w[llms-full.txt full-llms.txt].each do |route|
      write_site_file(root, route)
    end
    write_site_file(
      root,
      "feed.xml",
      "<rss><channel><lastBuildDate>#{FIXTURE_BUILD_TIME.rfc2822}</lastBuildDate></channel></rss>\n"
    )

    LEGACY_POSTS.each do |post_id, _route|
      write_post(
        root,
        post_id,
        <<~YAML
          layout: post
          title: Legacy #{post_id}
          category: engineering
          date: #{post_id[0, 10]} 12:00:00 -0500
          archive: true
          date_source: legacy_git_first_commit
        YAML
      )
    end

    write_post(
      root,
      "2026-06-07-new-post",
      <<~YAML
        layout: post
        title: New Post
        category: engineering
        date: 2026-06-07 12:00:00 -0400
      YAML
    )
    write_post(
      root,
      "2026-06-07-another-post",
      <<~YAML
        layout: post
        title: Another Post
        category: ai
        date: 2026-06-07 21:00:00 +0000
      YAML
    )
    write_editorial_pages(root)
    write_llms_file(root)
  end

  def write_post(root, post_id, metadata)
    post_path = File.join(root, "_posts", "#{post_id}.md")
    FileUtils.mkdir_p(File.dirname(post_path))
    File.write(post_path, "---\n#{metadata}---\n\nBody.\n")
    title = metadata[/^title:\s*(.+)$/, 1]&.strip
    return unless title
    return unless post_id.match?(/\A\d{4}-\d{2}-\d{2}-.+\z/)

    slug = post_id.sub(/\A\d{4}-\d{2}-\d{2}-/, "")
    timestamp = Time.parse(metadata[/^date:\s*(.+)$/, 1]).getlocal
    date = timestamp.strftime("%Y-%m-%d")
    route = "/blog/#{date.tr("-", "/")}/#{slug}.html"
    category = metadata[/^category:\s*(.+)$/, 1].to_s.strip
    write_card_png(File.join(root, "assets", "images", "social", "posts", "#{post_id}.png"), title)
    write_site_file(
      root,
      route.delete_prefix("/"),
      article_html(title, route, date, post_id, published_at: timestamp.iso8601, category: category)
    )
  end

  def write_editorial_pages(root)
    posts = Dir.glob(File.join(root, "_posts", "*.md")).map do |path|
      data = YAML.safe_load(File.read(path).split("---", 3)[1], permitted_classes: [Date, Time])
      slug = File.basename(path, ".md").sub(/\A\d{4}-\d{2}-\d{2}-/, "")
      date = data.fetch("date").getlocal
      [
        date,
        "/blog/#{date.strftime("%Y/%m/%d")}/#{slug}.html",
        CGI.escapeHTML(data.fetch("title")),
        data.fetch("category"),
        data["archive"]
      ]
    end.sort_by { |date, route, *| [date, route] }.reverse

    home_rows = posts.first(5).each_with_index.map do |(date, route, title, category, _archive), index|
      summary = post_summary(date.iso8601, category)
      if index.zero?
        %(<article class="home-featured"><h1><a href="#{route}">#{title}</a></h1>#{summary}</article>)
      else
        %(<li><h3><a href="#{route}">#{title}</a></h3>#{summary}</li>)
      end
    end
    home_content = home_rows.first.to_s
    if home_rows.size > 1
      home_content += %(<ol class="post-list--home home-more-posts" start="2">#{home_rows.drop(1).join}</ol>)
    end
    write_site_file(root, "index.html", website_html("Jameson Stone", body: home_content))

    archive = posts.group_by { |date, *| date.year }.map do |year, entries|
      rows = entries.map do |date, route, title, category, legacy|
        summary = post_summary(date.iso8601, category)
        provenance = legacy ? " Archive" : ""
        <<~HTML
          <li><a class="blog-post" href="#{route}">#{title}
          <div class="blog-post__details">#{summary}#{provenance}</div></a></li>
        HTML
      end.join
      <<~HTML
        <section class="blog-year" aria-labelledby="blog-year-#{year}">
        <h2 id="blog-year-#{year}">#{year}</h2><ul>#{rows}</ul></section>
      HTML
    end.join

    blog_source = File.join(root, "blog", "index.md")
    FileUtils.mkdir_p(File.dirname(blog_source))
    File.write(blog_source, <<~MARKDOWN)
      ---
      featured_post: #{FIXTURE_FEATURE_POST}
      featured_images:
        - #{FIXTURE_FEATURE_IMAGE}
        - #{FIXTURE_ALTERNATE_FEATURE_IMAGE}
      ---
      Blog.
    MARKDOWN
    image_path = FIXTURE_FEATURE_IMAGE.delete_prefix("/")
    alternate_image_path = FIXTURE_ALTERNATE_FEATURE_IMAGE.delete_prefix("/")
    image = File.binread(File.join(root, image_path))
    File.binwrite(File.join(root, alternate_image_path), image)
    write_site_file(root, image_path, image)
    write_site_file(root, alternate_image_path, image)
    feature_image = %(<img src="#{FIXTURE_FEATURE_IMAGE}" alt="" width="1200" height="630">)
    feature = <<~HTML
      <section class="blog-feature"><a href="#{FIXTURE_FEATURE_POST}">New Post
      <template data-blog-feature-images="#{FIXTURE_FEATURE_IMAGE},#{FIXTURE_ALTERNATE_FEATURE_IMAGE}">#{feature_image}</template>
      <noscript>#{feature_image}</noscript></a></section>
    HTML
    write_site_file(root, "blog/index.html", website_html("Blog", body: "#{feature}#{archive}"))
  end

  def post_summary(timestamp, category)
    label = category == "ai" ? "AI" : category.split("-").map(&:capitalize).join(" ")
    %(<time datetime="#{timestamp}">#{timestamp[0, 10]}</time><span class="category-label">#{label}</span>)
  end

  def website_html(title, body: "")
    url = "https://jamesonstone.github.io/"
    image = "https://jamesonstone.github.io/assets/images/social/default.png"
    <<~HTML
      <!doctype html>
      <html><head>
      <link rel="canonical" href="#{url}">
      <meta property="og:title" content="#{title}">
      <meta property="og:description" content="Fixture page.">
      <meta property="og:url" content="#{url}">
      <meta property="og:type" content="website">
      <meta property="og:image" content="#{image}">
      <meta property="og:image:width" content="1200">
      <meta property="og:image:height" content="630">
      <meta name="twitter:card" content="summary_large_image">
      <meta name="twitter:image" content="#{image}">
      </head><body>#{body}</body></html>
    HTML
  end

  def article_html(title, route, date, post_id, published_at: "#{date}T12:00:00-05:00", category: "engineering")
    url = "https://jamesonstone.github.io#{route}"
    image = "https://jamesonstone.github.io/assets/images/social/posts/#{post_id}.png"
    <<~HTML
      <!doctype html>
      <html><head>
      <link rel="canonical" href="#{url}">
      <meta property="og:title" content="#{title}">
      <meta property="og:description" content="Fixture description for #{title}.">
      <meta property="og:url" content="#{url}">
      <meta property="og:type" content="article">
      <meta property="og:image" content="#{image}">
      <meta property="og:image:width" content="1200">
      <meta property="og:image:height" content="630">
      <meta property="article:published_time" content="#{published_at}">
      <meta name="twitter:card" content="summary_large_image">
      <meta name="twitter:image" content="#{image}">
      </head><body><header class="post-header">#{post_summary(published_at, category)}</header></body></html>
    HTML
  end

  def write_card_png(path, title, width = 1200, height = 630, chunk: :text)
    row = "\x00".b + ("\xFB\xFA\xF4".b * width)
    raw = row * height
    ihdr = [width, height, 8, 2, 0, 0, 0].pack("NNCCCCC")
    if chunk == :itxt
      text = "Title".b + ("\0".b * 5) + title.encode("UTF-8").b
      text_type = "iTXt"
    else
      text = "Title\0".b + title.encode("ISO-8859-1").b
      text_type = "tEXt"
    end
    png = "\x89PNG\r\n\x1A\n".b
    png << png_chunk("IHDR", ihdr)
    png << png_chunk(text_type, text)
    png << png_chunk("IDAT", Zlib::Deflate.deflate(raw, 9))
    png << png_chunk("IEND", "".b)
    FileUtils.mkdir_p(File.dirname(path))
    File.binwrite(path, png)
  end

  def png_chunk(type, data)
    [data.bytesize].pack("N") + type + data + [Zlib.crc32(type + data)].pack("N")
  end

  def write_llms_file(root)
    write_llms_text(
      root,
      <<~MARKDOWN
        # Jameson Stone

        > Personal site fixture for posts, projects, and public pages.

        ## Primary Pages

        - [Home](https://jamesonstone.github.io/): Site index.
        - [Blog](https://jamesonstone.github.io/blog/): Writing archive.
        - [Art](https://jamesonstone.github.io/art/): Art index.
        - [Paintings](https://jamesonstone.github.io/paintings/): Painting archive.
        - [Projects](https://jamesonstone.github.io/projects/): Project notes.
        - [Kit](https://jamesonstone.github.io/kit/): Repository guidance for coding agents.
        - [HexPad](https://jamesonstone.github.io/hexpad/): Prompt drafting.
        - [About](https://jamesonstone.github.io/about/): Profile and contact.
        - [Reasoning Machines](https://jamesonstone.github.io/reasoning-machines/): Directory.
        - [Full content](https://jamesonstone.github.io/llms-full.txt): Content.
        - [Full alias](https://jamesonstone.github.io/full-llms.txt): Alias.
        - [RSS](https://jamesonstone.github.io/feed.xml): Feed.

        ## Latest Posts

        - [Another Post](https://jamesonstone.github.io#{FIXTURE_NEWEST_POST}): Fixture post.
        - [New Post](https://jamesonstone.github.io/blog/2026/06/07/new-post.html): Fixture post.
        - [Avro Schema](https://jamesonstone.github.io/blog/2020/03/04/avro-schema.html): Fixture post.
        - [Kotlin Consumer](https://jamesonstone.github.io/blog/2020/03/01/kotlinconsumer.html): Fixture post.
        - [Kubeless](https://jamesonstone.github.io/blog/2020/02/26/kubeless.html): Fixture post.
        - [Kubernetes Dashboard Part 2](https://jamesonstone.github.io/blog/2020/02/22/pt2-k8s-dashboard.html): Fixture post.
      MARKDOWN
    )
  end

  def write_llms_text(root, text)
    File.write(File.join(root, "llms.txt"), text)
    write_site_file(root, "llms.txt", text)
  end

  def install_link_preview_assets(root)
    FileUtils.mkdir_p(File.join(root, "assets", "js"))
    File.write(File.join(root, "assets", "js", "link-previews.js"), "var linkPreviews = true;\n")
    write_site_file(root, "assets/js/link-previews.js", "var linkPreviews = true;\n")
    write_site_file(
      root,
      "assets/css/site.css",
      ".link-preview { transition: opacity 120ms ease; }\n@media (prefers-reduced-motion: reduce) { .link-preview { transition: none; } }\n"
    )
  end

  def fixture_post_routes
    LEGACY_POSTS.values + [FIXTURE_FEATURE_POST, FIXTURE_NEWEST_POST]
  end

  def preview_index(x_posts:)
    posts = fixture_post_routes.to_h do |route|
      [route, { "title" => "Title", "date" => "June 7, 2026", "excerpt" => "" }]
    end
    JSON.generate({ "posts" => posts, "x" => x_posts })
  end

  def write_post_preview_html(root, json)
    snippet = <<~HTML
      <script type="application/json" id="link-preview-data">
      #{json}
      </script>
      <script src="/assets/js/link-previews.js" defer></script>
    HTML
    fixture_post_routes.each do |route|
      relative = route.delete_prefix("/")
      path = File.join(root, "_site", relative)
      existing = File.file?(path) ? File.read(path) : ""
      write_site_file(root, relative, "#{existing}\n#{snippet}")
    end
  end

  def write_site_file(root, route, body = "<!doctype html>\n")
    path = File.join(root, "_site", route)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, body)
  end

  def run_validator(root)
    Open3.capture3("ruby", "scripts/validate_site.rb", chdir: root)
  end
end
