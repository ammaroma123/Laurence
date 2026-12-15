# Reads the city + person picker ("3:7" = branch 3, holder 7; "3:" = branch only).
module PicksWhereabouts
  private

  def picked_whereabouts(value)
    branch_id, holder_id = value.to_s.split(":", 2)
    branch = current_store.branches.find_by(id: branch_id)
    return {} unless branch
    holder = branch.holders.find_by(id: holder_id) if holder_id.present?
    { branch: branch, holder: holder }
  end
end
