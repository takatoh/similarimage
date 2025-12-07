require 'find'
require 'pathname'
require 'similar_image/subcommand/base'


module SimilarImage::Subcommand

  class MakeIndexCommand < Subcommand

    IMAGE_TYPES = %w[.jpg .jpeg .png]

    def initialize
      @options ={}
      @parser = OptionParser.new do |opt|
        opt.banner = "Usage: #{opt.program_name} index [options] <imagedir>"
        opt.on('-a', '--append-to=FILE', 'Append to index file'){|v|
          @options[:append] = v
        }
        opt.on('-p', '--prefix=PATH', 'Add prefix path'){|v|
          @options[:prefix] = Pathname.new(v)
        }
        opt.on_tail('-h', '--help', 'Show this massage.'){
          print help
          exit 0
        }
      end
    end


    def exec(argv)
      if @options[:append]
        index = load_index(@options[:append])
        out = open(@options[:append], "a")
      else
        index = {}
        out = $stdout
      end

      dir = argv.shift

      Find.find(dir) do |f|
        f = Pathname.new(f)
        next unless (f.file? && IMAGE_TYPES.include?(f.extname))
        fr = @options[:prefix] ? f.relative_path_from(@options[:prefix]) : f
        next if index[fr.to_s]
        $stderr.puts f.to_s
        hist = SimilarImage.color_histogram(f.to_s)
        out.puts "#{fr.to_s}  #{hist}"
      end

      out.close
    end

    def load_index(index_file)
      index = {}
      File.readlines(index_file).each do |l|
        k, v = l.split(/ +/)
        index[k] = SimilarImage::ColorHistogram.parse(v)
      end
      index
    end

  end   # of class MakeIndexCommand

end   # of module SimilarImage::Subcommand
