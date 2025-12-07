module SimilarImage::Subcommand

  class Subcommand
  def parse(argv)
    @parser.parse! argv
  end

  def help
    @parser.help
  end
end

end   # of module SimilarImage::Subcommand
