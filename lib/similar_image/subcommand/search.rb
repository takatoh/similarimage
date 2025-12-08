require 'similar_image/subcommand/base'


module SimilarImage::Subcommand

  class SearchCommand < Subcommand

    def initialize
      @options ={
        :num => 10
      }
      @parser = OptionParser.new do |opt|
        opt.banner = "Usage: #{opt.program_name} search [options] <index> <image>"
        opt.on('-n=NUM', 'Top NUM of most similar images. default is 10.'){|v|
          @options[:num] = v.to_i
        }
        opt.on('-p', '--prefix=PATH', 'Specify prefix of orig image path.'){|v|
          @options[:prefix] = Pathname.new(v)
        }
        opt.on('--html', 'Format to HTML.'){|v|
          @options[:html] = true
        }
        opt.on('--html-prefix=URL', 'Add prefix for URL.'){|v|
          @options[:html_prefix] = v
        }
        #opt.on('--sombrero-url=URL', 'Link to Sombrero.'){|v|
        #  @options[:sombrero_url] = v
        #}
        opt.on_tail('-h', '--help', 'Show this massage.'){
          print help
          exit 0
        }
      end
    end


    TEMPLATE = <<EOT
<html>
<head>
  <title>Similar images</title>
</head>

<body>
  <h1>Similar images</h1>
  <table>
    <tr><th>Score</th><th>Image</th><th>Path</th></tr>
    <tr>
      <td><b>ORIGINAL</b></td>
      <td><img src="<%= @orig_image_url %>" /></td>
      <!-- <td><a href="<%= @orig_sombrero_url %>" target="_blank"><%= @orig_sombrero_url %></a></td> -->
    </tr>
    <%- @result.each do |r| -%>
    <tr>
      <td><%= "%8.6f" % r[0] %></td>
      <td><img src="<%= r[1] %>" /></td>
      <td><a href="<%= r[2] %>" target="_blank"><%= r[2] %></a></td>
    </tr>
    <%- end -%>
  </table>
</body>
</html>
EOT


    def exec(argv)
      unless argv.size == 2
        print @parser.help
        exit 0
      end
      @index = load_index(ARGV.shift)
      @orig_image = ARGV.shift
      @result = search
      @orig_image = if @options[:prefix]
        Pathname.new(@orig_image).relative_path_from(@options[:prefix]).to_s
      else
        @orig_image
      end
      if @options[:html]
        if @options[:html_prefix]
          @orig_image_url = File.join(@options[:html_prefix], @orig_image)
          #@orig_sombrero_url = @orig_image_url
          @result.map! do |r|
            file_url = File.join(@options[:html_prefix], r[1])
            [r[0], file_url, file_url]
          end
          #if @options[:sombrero_url]
          #  md5 = /[0-9a-f]{32}/.match(@orig_image_url)[0]
          #  @orig_sombrero_url = File.join(@options[:sombrero_url], 'photo/md5', md5)
          #  @result.map! do |r|
          #    md5 = /[0-9a-f]{32}/.match(r[1])[0]
          #    sombrero_url = File.join(@options[:sombrero_url], "photo/md5", md5)
          #    r[2] = sombrero_url
          #    r
          #  end
          #end
        else
          @orig_image_url = @orig_image
          @result.map!{|r| [r[0], r[1], r[1]] }
        end
        script = ERB.new(TEMPLATE, nil, "-")
        script.run(binding)
      else
        puts ""
        puts "Original image: #{@orig_image}"
        puts "Similar images:"
        puts " Score     Path"
        puts "------------------------------------------------------------"
        @result.each do |i|
          path = if @options[:html_prefix]
            File.join(@options[:html_prefix], i[1])
          #elsif @options[:sombrero_url]
          #  md5 = /[0-9a-f]{32}/.match(i[1])[0]
          #  File.join(@options[:sombrero_url], "photo/md5", md5)
          else
            i[1]
          end
          printf("%8.6f  %s\n", i[0], path)
        end
      end
    end


    def load_index(index_file)
      index = {}
      File.readlines(index_file).each do |l|
        k, v = l.split(/ +/)
        index[k] = SimilarImage::ColorHistogram.parse(v)
      end
      index
    end

    def search
      image = Pathname.new(@orig_image)
      image_r = @options[:prefix] ? image.relative_path_from(@options[:prefix]) : image
      orig_hist = @index[image_r.to_s] || SimilarImage.color_histogram(image)
      res = []
      @index.each do |filename, hist|
        res << [orig_hist.intersection(hist), filename]
      end
      res.sort!{|a,b| b[0] <=> a[0]}
      n = @options[:num]
      if @index[image_r.to_s]
        res[0..n].delete_if{|a| a[1] == image_r.to_s}
      else
        res[0...n]
      end
    end

  end   # of class SearchCommand

end   # of module SimilarImage::Subcommand
