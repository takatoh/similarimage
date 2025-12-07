require 'similar_image/subcommand/base'


module SimilarImage::Subcommand

  class CompareCommand < Subcommand

    def initialize
      @options ={}
      @parser = OptionParser.new do |opt|
        opt.banner = "Usage: #{opt.program_name} compare [options] <file1> <file2>"
        opt.on('-i', '--index=FILE', 'print to index file.'){|v| @options[:index] = v}
        opt.on_tail('-h', '--help', 'Show this massage.'){
          print help
          exit 0
        }
      end
    end

    def exec(argv)
      if @options[:index]
        index = {}
        File.readlines(@options[:index]).each do |l|
          k, v = l.split(/ +/)
          index[k] = SimilarImage::ColorHistogram.parse(v)
        end
        hist_1 = index[ARGV.shift]
        hist_2 = index[ARGV.shift]
      else
        hist_1 = SimilarImage.color_histogram(ARGV.shift)
        hist_2 = SimilarImage.color_histogram(ARGV.shift)
      end
      puts hist_1.intersection(hist_2)
    end

  end   # of class CompareCommand

end   # of meodule SimilarImage::Subcommand
