class RegistrationsController < InertiaController
  allow_unauthenticated_access
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_registration_path, alert: "Try again later." }

  def new
    render inertia: {}
  end

  def create
    # If a user is signing up as an admin, we want to create an org and associate their account
    # to that org. Otherwise, we just create a user with the tenant role. That user
    # becomes an Org admin.

    user = User.new(user_signup_params)

    case business_signup_params.to_h
    in { role_kind: 'admin', organization: { name: String } => org_params }
      user.role = :admin
      user.organization = Organization.new(org_params)
    else
      user.role = :tenant
    end

    if user.save
      start_new_session_for user
      redirect_to root_path, notice: "Welcome to Domochi!"
    else
      redirect_to new_registration_path, inertia: { errors: user.errors }
    end
  end

  private
  def user_signup_params
    params.permit(
      :first_name,
      :middle_name,
      :last_name,
      :phone_number,
      :email_address,     
      :password,
      :password_confirmation,
    )
  end

  def business_signup_params
    params.permit(
      :role_kind,
      organization: [
        :name,
        :address_line_1,
        :address_line_2,
        :city,
        :region,
        :country,
        :postal_code
      ]
    )
  end

  def new_admin_signup?
    registration_params[:role_kind] == "admin"
  end
end
