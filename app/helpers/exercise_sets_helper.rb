module ExerciseSetsHelper
  def format_set(set)
    if set.weight.present?
      "#{format_weight(set.weight)} кг × #{set.repetitions}"
    else
      set.repetitions.to_s
    end
  end

  private

  def format_weight(weight)
    weight.to_s.sub(/\.0$/, "")
  end
end
