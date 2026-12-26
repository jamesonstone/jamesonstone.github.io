#!/usr/bin/env ruby
# frozen_string_literal: true

require "fileutils"
require "json"
require "minitest/autorun"
require "open3"
require "tmpdir"

class MachineContentTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def test_normal_pages_build_generates_only_public_content_and_matching_alias
    Dir.mktmpdir("machine-content") do |temporary_root|
      root = File.realpath(temporary_root)
      %w[_config.yml _data _layouts _includes _posts assets index.md about.md projects.md
         reasoning-machines.md kit hexpad paintings art blog feed.xml llms.txt llms-full.txt full-llms.txt
         metrics].each do |path|
        FileUtils.cp_r(File.join(ROOT, path), root)
      end
      FileUtils.mkdir_p(File.join(root, "docs"))
      FileUtils.mkdir_p(File.join(root, "_drafts"))
      FileUtils.mkdir_p(File.join(root, "metrics-worker"))
      File.write(File.join(root, "metrics-worker", "index.mjs"), "WORKER_SENTINEL")
      File.write(File.join(root, "docs", "internal.md"), "INTERNAL_SENTINEL")
      File.write(File.join(root, "_drafts", "draft.md"), "---\nlayout: post\ntitle: Draft\n---\nDRAFT_SENTINEL")
      File.write(File.join(root, "unlisted.md"), "---\nlayout: default\n---\nUNLISTED_SENTINEL")
      write_post(root, "2000-01-01-private.md", "published: false", "PRIVATE_SENTINEL")
      write_post(root, "2999-01-01-future.md", "", "FUTURE_SENTINEL")
      code_body = "if [ 1 -lt 2 ]; then echo '<keep>'; fi\nprintf '```'\n<html>\nlayout: example\npermalink: /example/\n{% literal %}"
      code = "```sh\n#{code_body}\n```"
      File.write(File.join(root, "_posts", "fixture-snippet.txt"), "RELATIVE_SNIPPET_SENTINEL")
      write_post(root, "2000-01-02-public.md", "", "PUBLIC_SENTINEL Research & development.\n\n{{ page.title }}\n\n{% include_relative fixture-snippet.txt %}\n\n{% raw %}#{code}{% endraw %}\n\n[Home](/)")
      write_post(root, "2000-01-03-explicit.md", "excerpt: \"<p>Explicit social excerpt.</p>\"", "BODY_SHOULD_NOT_WIN")
      override = File.join(root, "_metrics-test.yml")
      config = "#{root}/_config.yml,#{override}"
      File.write(override, "metrics_worker_origin: ''\n")
      stdout, stderr, status = Open3.capture3(
        "bundle", "exec", "jekyll", "build", "--safe", "--source", root, "--config", config,
        "--destination", File.join(root, "_site"), chdir: ROOT
      )
      assert status.success?, "#{stdout}\n#{stderr}"
      full = File.read(File.join(root, "_site", "llms-full.txt"))
      assert_equal full, File.read(File.join(root, "_site", "full-llms.txt"))
      assert full.start_with?("# Jameson Stone"), full[0, 100]
      assert_includes full, "PUBLIC_SENTINEL"
      assert_includes full, code_body
      assert_match(/```\n#{Regexp.escape(code_body)}\n+```/, full)
      assert_includes full, "RELATIVE_SNIPPET_SENTINEL"
      public_post = full.split("Source: https://jamesonstone.io/blog/2000/01/02/public.html").last
      assert_includes public_post, "Fixture"
      assert_includes full, "[Home](https://jamesonstone.io/)"
      %w[INTERNAL_SENTINEL DRAFT_SENTINEL PRIVATE_SENTINEL FUTURE_SENTINEL UNLISTED_SENTINEL].each do |secret|
        refute_includes full, secret
      end
      # Generated shell/metadata must be clean; fenced examples may contain these strings.
      generated = full.gsub(/^(`{3})[^\n]*\n.*?^\1[ \t]*$/m, "")
      refute_match(/<\/?(?:html|body|nav|footer|header|ul|li)\b|^layout:|^permalink:|\{%/, generated)
      %w[amoteofdust continuity thelightthatbeckons].each do |painting|
        assert_match(%r{^ {0,3}- !\[[^\]]+\]\(https://jamesonstone\.io/assets/images/paintings/#{painting}\.jpg\)$}, full)
      end
      assert_includes full, "![A Mote of Dust Suspended in a Sunbeam]"
      assert_includes full, "[Art index](https://jamesonstone.io/art/)"
      about = full[/Source: https:\/\/jamesonstone\.io\/about\/\n(.*?)\n## Reasoning Machines\n/m, 1]
      assert about, "expected a public About section"
      image_url = "https://jamesonstone.io/assets/images/art/keep-it-lit-shelter-the-flame.webp"
      art_post_url = "https://jamesonstone.io/blog/2026/12/10/keep-it-lit.html"
      assert_match(/^ {0,3}\[!\[[^\]]+\]\(#{Regexp.escape(image_url)}\)\]\(#{Regexp.escape(art_post_url)}\)$/, about)
      about_page = File.read(File.join(root, "_site", "about", "index.html"))
      assert_match(%r{<a href="/blog/2026/12/10/keep-it-lit\.html">\s*<img src="/assets/images/art/keep-it-lit-shelter-the-flame\.webp"}, about_page)
      assert_includes about, "[keep it lit](#{art_post_url})"
      projects = File.read(File.join(root, "_site", "projects", "index.html"))
      assert_match(/<header[^>]*\bid="projects"[^>]*>\s*<h1>Projects<\/h1>/, projects)
      assert_match(%r{<ul class="project-list project-list--featured">\s*<li class="project-list__lead">\s*<article[^>]*>\s*<h3><a href="/kit/">Kit</a>}, projects)
      %w[ghost cat].each do |subject|
        assert_includes full, "https://jamesonstone.io/assets/images/art/rubber-hose-#{subject}.webp"
      end
      assert_art_previews(File.join(root, "_site"))
      assert_reasoning_machines_directory(File.join(root, "_site"), full)
      assert_product_pages(File.join(root, "_site"), full)
      assert_hexpad_export(full)
      assert_includes File.read(File.join(root, "_site", "llms.txt")), "[InExo AI](https://inexo.ai/)"
      assert_includes full, "The Internet was Always Just a Transport Layer"
      index = File.read(File.join(root, "_site", "index.html"))
      assert_includes index, 'id="site-family"'
      refute_includes index, 'site-family-list'
      assert_includes index, 'property="og:title" content="Jameson Stone"'
      assert_includes index, 'property="og:type" content="website"'
      assert_includes index, 'property="og:image" content="https://jamesonstone.io/assets/images/social/default.png"'
      assert_includes index, 'property="og:image:width" content="1200"'
      assert_includes index, 'property="og:image:height" content="630"'
      assert_includes index, 'name="twitter:card" content="summary_large_image"'
      assert_includes index, 'property="og:description" content="Notes, archive posts, paintings, and projects by Jameson Stone."'
      refute_includes index, 'name="twitter:site"'
      refute_includes index, 'name="twitter:creator"'
      refute_includes index, "article:published_time"
      archive = File.read(File.join(root, "_site", "blog", "index.html"))
      fixture_year = archive[/<section class="blog-year" aria-labelledby="blog-year-2000">.*?<\/section>/m]
      assert fixture_year, "expected a section for the fixture posts' year"
      assert_equal ["/blog/2000/01/03/explicit.html", "/blog/2000/01/02/public.html"],
                   fixture_year.scan(/class="blog-post" href="([^"]+)"/).flatten
      refute_includes archive, 'href="/blog/2999/01/01/future.html"'
      preview = File.read(File.join(root, "_site", "blog", "2026", "11", "15", "micromanaging-the-model.html"))
      assert_includes preview, 'property="og:title" content="Micromanaging the Model"'
      assert_includes preview, 'property="og:type" content="article"'
      assert_includes preview, 'property="og:image" content="https://jamesonstone.io/assets/images/social/posts/2026-11-15-micromanaging-the-model.png"'
      assert_includes preview, "A skill is micromanagement written down."
      assert_match(/property="article:published_time" content="2026-11-15T/, preview)
      refute_includes preview, 'name="twitter:site"'
      fallback = File.read(File.join(root, "_site", "blog", "2000", "01", "02", "public.html"))
      assert_match(/property="og:description" content="[^"]*PUBLIC_SENTINEL/, fallback)
      assert_match(/property="og:description" content="[^"]*Research &amp; development\./, fallback)
      refute_match(/property="og:description" content="[^"]*&amp;amp;/, fallback)
      assert_includes fallback, 'property="og:image" content="https://jamesonstone.io/assets/images/social/default.png"'
      assert_includes fallback, 'property="og:type" content="article"'
      assert_includes fallback, 'name="twitter:card" content="summary_large_image"'
      explicit = File.read(File.join(root, "_site", "blog", "2000", "01", "03", "explicit.html"))
      assert_includes explicit, 'property="og:description" content="Explicit social excerpt."'
      refute_match(/property="og:description" content="[^"]*BODY_SHOULD_NOT_WIN/, explicit)
      assert_includes explicit, 'property="og:image" content="https://jamesonstone.io/assets/images/social/default.png"'
      expertise = File.read(File.join(root, "_site", "blog", "2026", "11", "04", "expertise-is-learned-structure.html"))
      assert_match(/property="og:description" content="Expertise is learned structure\./, expertise)
      refute_match(/property="og:description" content="tl;dr:/, expertise)
      metrics = File.read(File.join(root, "_site", "metrics", "index.html"))
      assert_includes metrics, 'name="robots" content="noindex, nofollow"'
      refute_includes metrics, 'http-equiv="refresh"'
      refute_includes archive, 'data-collector='
      refute_includes fallback, 'data-collector='
      refute File.exist?(File.join(root, "_site", "metrics-worker"))
      paths = JSON.parse(File.read(File.join(root, "_site", "metrics", "blog-paths.json")))
      assert_includes paths, "/blog/2000/01/02/public.html"
      refute_includes paths, "/blog/2000/01/01/private.html"
      refute_includes paths, "/blog/2999/01/01/future.html"

      # Preview flags must not expand the machine-readable publication boundary.
      File.write(override, "metrics_worker_origin: https://metrics.example.test\n")
      stdout, stderr, status = Open3.capture3(
        "bundle", "exec", "jekyll", "build", "--safe", "--drafts", "--unpublished", "--future",
        "--source", root, "--config", config, "--destination", File.join(root, "_site"), chdir: ROOT
      )
      assert status.success?, "#{stdout}\n#{stderr}"
      metrics = File.read(File.join(root, "_site", "metrics", "index.html"))
      assert_includes metrics, 'url=https://metrics.example.test/metrics/'
      assert_includes File.read(File.join(root, "_site", "blog", "index.html")), 'data-blog-path="/blog/"'
      assert_includes File.read(File.join(root, "_site", "blog", "2000", "01", "02", "public.html")),
                      'data-collector="https://metrics.example.test" data-blog-path="/blog/2000/01/02/public.html"'
      %w[index.html blog/2000/01/01/private.html blog/2999/01/01/future.html].each do |route|
        refute_includes File.read(File.join(root, "_site", route)), 'data-collector='
      end
      assert_equal paths, JSON.parse(File.read(File.join(root, "_site", "metrics", "blog-paths.json")))
      refute File.exist?(File.join(root, "_site", "metrics-worker"))
      preview_full = File.read(File.join(root, "_site", "llms-full.txt"))
      assert_equal full.gsub(/\n{3,}/, "\n\n").strip, preview_full.gsub(/\n{3,}/, "\n\n").strip

    end
  end

  private

  def assert_product_pages(site, full)
    %w[kit hexpad].each do |product|
      page = File.read(File.join(site, product, "index.html"))
      assert_includes page, '<body class="is-section-index is-project-page">'
      assert_includes page, '<header class="section-masthead product-hero">'
      assert_includes page, 'href="/projects/" aria-current="location"'
      assert_includes page, %(rel="canonical" href="https://jamesonstone.io/#{product}/")
      assert_includes page, 'id="install"'
    end

    kit = full[%r{^Source: https://jamesonstone\.io/kit/$\n(.*?)^## HexPad$}m, 1]
    assert kit, "expected a public Kit section"
    assert_includes kit, "[Download Kit](https://github.com/jamesonstone/kit/releases/latest)"
    assert_includes kit, "[View source on GitHub](https://github.com/jamesonstone/kit)"
    assert_match(%r{^go install github\.com/jamesonstone/kit/v3/cmd/kit@latest$}, kit)
    assert_match(/^## Why Kit exists$/, kit)
    assert_includes kit, "[What the Repo Knows](https://jamesonstone.io/blog/2026/11/22/coding-agent-harness-research-what-the-repo-knows.html)"
  end

  def assert_hexpad_export(full)
    section = full[%r{^Source: https://jamesonstone\.io/hexpad/$\n(.*?)^## Paintings$}m, 1]
    assert section, "expected a public HexPad section"
    html, stderr, status = Open3.capture3(
      "bundle", "exec", "ruby", "-e", 'require "kramdown"; puts Kramdown::Document.new(STDIN.read).to_html',
      stdin_data: section, chdir: ROOT
    )
    assert status.success?, stderr
    assert_includes html, '<a href="https://github.com/jamesonstone/hexpad/releases/latest">Download the VSIX</a>'
    assert_includes html, '<a href="https://github.com/jamesonstone/hexpad">View source on GitHub</a>'
    assert_match(/<ol>\s*<li>Download the .*?latest GitHub release.*?<\/ol>/m, html)
    assert_equal 1, html.scan("<pre").length, "only the sample draft should render as a code block"
  end

  def assert_reasoning_machines_directory(site, full)
    directory = File.read(File.join(site, "reasoning-machines", "index.html"))
    assert_match(/<header class="section-masthead" id="reasoning-machines">\s*<h1>Reasoning Machines<\/h1>/, directory)
    assert_includes directory, 'href="/reasoning-machines/" aria-current="page"'
    assert_includes directory, 'href="/llms.txt" aria-label='
    assert_includes directory, 'href="/full-llms.txt" aria-label='
    assert_includes directory, 'rel="describedby"'
    refute_includes directory, '<pre'

    section = full[%r{^Source: https://jamesonstone\.io/reasoning-machines/$\n(.*?)^## Projects$}m, 1]
    assert section, "expected a public Reasoning Machines section"
    assert_includes section, "## Studio and organizations"
    assert_includes section, "## Research tools"
    {
      "Reasoning Machines" => "https://reasoningmachines.co/",
      "Applied Symbolics" => "https://github.com/appliedsymbolics",
      "Ambient OS" => "https://ambientos.dev/",
      "OpenCarrier" => "https://opencarrier.dev/",
      "OpenVital" => "https://openvital.co/",
      "InExo AI" => "https://inexo.ai/",
      "LiminaDev" => "https://limina-dev.github.io/",
      "Spectral7" => "https://github.com/spectral7-ltd",
      "Scout" => "https://scout.jamesonstone.io/",
      "Narrowband" => "https://narrowband.jamesonstone.io/",
      "All projects & source code" => "https://jamesonstone.io/projects/"
    }.each do |label, url|
      assert_includes section, "[#{label}](#{url})"
      browser_url = url.delete_prefix("https://jamesonstone.io")
      assert_includes directory, %(href="#{browser_url}")
    end
  end

  def assert_art_previews(site)
    art = File.read(File.join(site, "art", "index.html"))
    gallery = File.read(File.join(site, "paintings", "index.html"))
    assert_includes art[/<body class="([^"]*)"/, 1].to_s.split, "is-art-index"
    refute_includes gallery[/<body class="([^"]*)"/, 1].to_s.split, "is-art-index"
    %w[art-paintings art-posts].each do |label|
      assert_includes art, %(<div class="art-strip" role="group" aria-labelledby="#{label}" tabindex="0">)
    end
    assert_art_preview_columns(art)
    {
      "talk-in-a-world-of-action" => "100% 50%",
      "endless-summer" => "50% 85%"
    }.each do |slug, position|
      preview = art[%r{<img src="/assets/images/art/#{slug}\.webp"[^>]*>}]
      assert preview, "expected #{slug} in the Art carousel"
      assert_includes preview, %(style="object-position: #{position}")
      post = File.read(File.join(site, "blog", "2026", "12", "20", "#{slug}.html"))
      refute_includes post, "object-position:"
    end
    section = art[%r{<section\b[^>]*\baria-labelledby="art-paintings">(.*?)</section>}m, 1]
    assert section, "expected a Paintings section"
    previews = section.scan(%r{<article>(.*?)</article>}m).flatten
    entries = gallery.scan(%r{<li>\s*<img id="([^"]+)" src="([^"]+)"[^>]*>\s*<h2>(.*?)</h2>}m)
    assert_equal 3, entries.size
    assert_equal entries.size, previews.size

    entries.zip(previews).each do |(id, original, title), preview|
      assert_includes preview, %(<h3><a href="/paintings/##{id}">#{title}</a></h3>)
      images = preview.scan(%r{<img\b[^>]*>})
      assert_equal 1, images.size
      assert_includes preview, '<div class="art-images">'
      source = original.sub(/\.jpg\z/, "-home.jpg")
      assert_includes images.first, %(src="#{source}")
      assert_includes images.first, 'loading="lazy"'
      assert File.file?(File.join(site, source))
    end
  end

  def assert_art_preview_columns(art)
    strip = art[%r{<div class="art-strip"[^>]*aria-labelledby="art-posts"[^>]*>(.*?)</section>}m, 1]
    assert strip, "expected an Art strip"
    counts = strip.scan(%r{<article style="--art-image-count: (\d+)">(.*?)</article>}m).map do |count, preview|
      assert_equal count.to_i, preview.scan(/<img\b/).size
      assert_equal 1, preview.scan(%r{<h3><a href="/blog/}).size
      count.to_i
    end
    assert_equal strip.scan(/<article\b/).size, counts.size
    assert_includes counts, 1
    assert_includes counts, 2
  end

  def write_post(root, name, extra, body)
    File.write(File.join(root, "_posts", name),
               "---\nlayout: post\ntitle: Fixture\ndate: #{name[0, 10]}\n#{extra}\n---\n#{body}\n")
  end
end
