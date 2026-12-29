import 'package:di360_flutter/feature/account/view/account_view_screen.dart';
import 'package:di360_flutter/feature/account_pay_requests/view/account_pay_requests_view.dart';
import 'package:di360_flutter/feature/account_pay_requests/view/ip_account_pay_requests_view.dart';
import 'package:di360_flutter/feature/add_catalogues/view/add_catalogue_screen.dart';
import 'package:di360_flutter/feature/add_catalogues/view/my_catalogue_filter_widget.dart';
import 'package:di360_flutter/feature/add_catalogues/view/my_catalogues_screen.dart';
import 'package:di360_flutter/feature/add_directors/view/add_director_view.dart';
import 'package:di360_flutter/feature/add_directors/view/my_director/my_director_screen.dart';
import 'package:di360_flutter/feature/add_news_feed/view/add_news_feed_screen.dart';
import 'package:di360_flutter/feature/applied_job.dart/view/applied_job_screen.dart';
import 'package:di360_flutter/feature/banners/view/add_banners_screen.dart';
import 'package:di360_flutter/feature/banners/view/banners_list_screen.dart';
import 'package:di360_flutter/feature/campaign/view/create_campaign_view.dart';
import 'package:di360_flutter/feature/catalogue/view/catalogue_details_screen.dart';
import 'package:di360_flutter/feature/catalogue/view/catalogue_filter_screen.dart';
import 'package:di360_flutter/feature/catalogue/view/catalogue_screen.dart';
import 'package:di360_flutter/feature/clients/view/clients_screen.dart';
import 'package:di360_flutter/feature/community/view/community_market_view.dart';
import 'package:di360_flutter/feature/community/view/contact_filter_view.dart';
import 'package:di360_flutter/feature/community/view/contacts_view.dart';
import 'package:di360_flutter/feature/community/view/create_category_view.dart';
import 'package:di360_flutter/feature/community/view/create_contact_view.dart';
import 'package:di360_flutter/feature/community/view/join_request_view.dart';
import 'package:di360_flutter/feature/community/view/membership_registration_view.dart';
import 'package:di360_flutter/feature/community/view/news_feed_categories_view.dart';
import 'package:di360_flutter/feature/community/view/partnership_registration_view.dart';
import 'package:di360_flutter/feature/community/view/partnership_request_view.dart';
import 'package:di360_flutter/feature/dash_board/dash_board.dart';
import 'package:di360_flutter/feature/dash_board/dash_board_view_model.dart';
import 'package:di360_flutter/feature/directors/view/director_details/director_details_screen.dart';
import 'package:di360_flutter/feature/directors/view/director_details/director_quicklincks.dart';
import 'package:di360_flutter/feature/directors/view/director_screen.dart';
import 'package:di360_flutter/feature/directors/view/directories_filter_screen.dart';
import 'package:di360_flutter/feature/directors/view/join_community_view.dart';
import 'package:di360_flutter/feature/directors/view/partnership_community_request_view.dart';
import 'package:di360_flutter/feature/enquiries/view/enquiries_screen.dart';
import 'package:di360_flutter/feature/enquiries/view/enquiry_messages_view.dart';
import 'package:di360_flutter/feature/job_create/view/job_create_view.dart';
import 'package:di360_flutter/feature/job_create/view_model.dart/job_create_view_model.dart';
import 'package:di360_flutter/feature/job_listings/view/job_listing_applicants_messege.dart';
import 'package:di360_flutter/feature/job_listings/view/job_listing_applicants_screen.dart';
import 'package:di360_flutter/feature/job_listings/view/job_listing_screen.dart';
import 'package:di360_flutter/feature/job_profile/view/job_profile_view.dart';
import 'package:di360_flutter/feature/job_profile/view_model/job_profile_create_view_model.dart';
import 'package:di360_flutter/feature/job_profile_listing/view/interested_screen.dart';
import 'package:di360_flutter/feature/job_profile_listing/view/job_profile_screen.dart';
import 'package:di360_flutter/feature/job_profile_listing/view/job_profile_talent_message.dart';
import 'package:di360_flutter/feature/job_profile_listing/view/my_job_profile_screen.dart';
import 'package:di360_flutter/feature/job_seek/model/job.dart';
import 'package:di360_flutter/feature/job_seek/view/apply_job_view.dart';
import 'package:di360_flutter/feature/job_seek/view/job_details.dart';
import 'package:di360_flutter/feature/job_seek/view/job_seek_filter.dart';
import 'package:di360_flutter/feature/learning_hub/model_class/new_course_model.dart';
import 'package:di360_flutter/feature/learning_hub/view/add_course.dart';
import 'package:di360_flutter/feature/learning_hub/view/contacts.dart';
import 'package:di360_flutter/feature/learning_hub/view/course_booking_details.dart';
import 'package:di360_flutter/feature/learning_hub/view/course_info.dart';
import 'package:di360_flutter/feature/learning_hub/view/course_preview_screen.dart';
import 'package:di360_flutter/feature/learning_hub/view/notification_filter_view.dart';
import 'package:di360_flutter/feature/learning_hub/view/promotion_filter_view.dart';
import 'package:di360_flutter/feature/learning_hub/view/transaction_filter_view.dart';
import 'package:di360_flutter/feature/market_place_learning_hub/view/learning_hub_view/learning_hub_filter_screen.dart';
import 'package:di360_flutter/feature/learning_hub/view/learning_hub_screen.dart';
import 'package:di360_flutter/feature/learning_hub/view/new_course_screen.dart';
import 'package:di360_flutter/feature/learning_hub/view/registered_users_view.dart';
import 'package:di360_flutter/feature/learning_hub/view/terms_and_conditions.dart';
import 'package:di360_flutter/feature/login/login_screen.dart';
import 'package:di360_flutter/feature/login/login_view_model/login_view_model.dart';
import 'package:di360_flutter/feature/campaign/view/campaign_listing_view.dart';
import 'package:di360_flutter/feature/forgot_password/view/forgot_password_screen.dart';
import 'package:di360_flutter/feature/market_place_learning_hub/view/learning_hub_view/course_detail_screen.dart';
import 'package:di360_flutter/feature/market_place_learning_hub/view/learning_hub_view/learning_hub_master_view.dart';
import 'package:di360_flutter/feature/market_place_learning_hub/view/learning_hub_view/product_purchase_view.dart';
import 'package:di360_flutter/feature/market_place_learning_hub/view/learning_hub_view/registration_success_view.dart';
import 'package:di360_flutter/feature/market_place_learning_hub/view/learning_hub_view/secure_payment_view.dart';
import 'package:di360_flutter/feature/my_appointments/view/appoinment_screen.dart';
import 'package:di360_flutter/feature/favourites/view/favourite_filter_view.dart';
import 'package:di360_flutter/feature/favourites/view/favourites_view.dart';
import 'package:di360_flutter/feature/my_favourites/view/my_favourites_view.dart';
import 'package:di360_flutter/feature/my_learning_hub/view/my_learning_hub_screen.dart';
import 'package:di360_flutter/feature/my_orders/view/my_orders_filter_view.dart';
import 'package:di360_flutter/feature/my_orders/view/my_orders_view.dart';
import 'package:di360_flutter/feature/my_orders/view/order_detail_view.dart';
import 'package:di360_flutter/feature/news_feed/view/news_feed_screen.dart';
import 'package:di360_flutter/feature/news_feed_community/view/add_news_feed_community_view.dart';
import 'package:di360_flutter/feature/news_feed_community/view/news_feed_community_view.dart';
import 'package:di360_flutter/feature/notifications/view/notification_screen.dart';
import 'package:di360_flutter/feature/orders/view/order_detail_view.dart';
import 'package:di360_flutter/feature/orders/view/order_filter_view.dart';
import 'package:di360_flutter/feature/orders/view/orders_view.dart';
import 'package:di360_flutter/feature/pre_login/pre_login_screen.dart';
import 'package:di360_flutter/feature/professional_add_director/view/add_profess_director/add_profess_director_screen.dart';
import 'package:di360_flutter/feature/professional_add_director/view/professional_director_view/professional_director_screen.dart';
import 'package:di360_flutter/feature/promotions/view/promotions_view.dart' as Routelist;
import 'package:di360_flutter/feature/promotions/view/promotions_view.dart';
import 'package:di360_flutter/feature/purchased_products/view/purchased_order_items_filter_view.dart';
import 'package:di360_flutter/feature/purchased_products/view/purchased_order_items_view.dart';
import 'package:di360_flutter/feature/shipping_address/view/add_shipping_address_view.dart';
import 'package:di360_flutter/feature/shipping_address/view/shipping_address_view.dart';
import 'package:di360_flutter/feature/shipping_charges/view/shipping_charges_view.dart';
import 'package:di360_flutter/feature/sign_up/views/role_selection_screen.dart';
import 'package:di360_flutter/feature/sign_up/views/signup_screen.dart';
import 'package:di360_flutter/feature/sign_up/views/terms_and_conditions.dart';
import 'package:di360_flutter/feature/splash/splash_screen.dart';
import 'package:di360_flutter/feature/supllies_module/view/supplies_detail_view.dart';
import 'package:di360_flutter/feature/supllies_module/view/supplies_module_filter_view.dart';
import 'package:di360_flutter/feature/supllies_module/view/supplies_module_view.dart';
import 'package:di360_flutter/feature/supplies/view/add_news_address_view.dart';
import 'package:di360_flutter/feature/supplies/view/order_request_review_view.dart';
import 'package:di360_flutter/feature/supplies/view/order_success_screen.dart';
import 'package:di360_flutter/feature/supplies/view/secure_online_payment_view.dart';
import 'package:di360_flutter/feature/supplies/view/supplies_cart_view.dart';
import 'package:di360_flutter/feature/supplies/view/supplies_details_view.dart';
import 'package:di360_flutter/feature/supplies/view/supplies_marketplace_view.dart';
import 'package:di360_flutter/feature/supplies/view/supplies_view_options_detail_view.dart';
import 'package:di360_flutter/feature/supplies/widgets/send_enquiry_screen.dart';
import 'package:di360_flutter/feature/supplies_enquiries/view/supplies_enquiries_detail_view.dart';
import 'package:di360_flutter/feature/supplies_enquiries/view/supplies_enquiries_view.dart';
import 'package:di360_flutter/feature/supplies_enquiries/widgets/send_reply_screen.dart';
import 'package:di360_flutter/feature/support/view/support_messenger_view.dart';
import 'package:di360_flutter/feature/support/view/support_view.dart';
import 'package:di360_flutter/feature/talent_enquiries/view/talent_enquiries_view.dart';
import 'package:di360_flutter/feature/talent_listing/view/talent_listing_filter.dart';
import 'package:di360_flutter/feature/talent_listing/view/talent_listing_message_screen.dart';
import 'package:di360_flutter/feature/talent_listing/view/talent_listing_screen.dart';
import 'package:di360_flutter/feature/talents/model/talents_res.dart';
import 'package:di360_flutter/feature/talents/views/talent_preview.dart';
import 'package:di360_flutter/feature/talents/views/talents_details_view.dart';
import 'package:di360_flutter/feature/talents/views/talents_filter_screen.dart';
import 'package:di360_flutter/feature/talents/views/talents_hire_me_screen.dart';
import 'package:di360_flutter/feature/team_members/view/create_team_member_view.dart';
import 'package:di360_flutter/feature/team_members/view/team_members_listing_view.dart';
import 'package:di360_flutter/feature/view_profile/view/professional_view_profile_screen.dart';
import 'package:di360_flutter/feature/view_profile/view/view_profile_view.dart';
import 'package:provider/provider.dart';
import 'route_list.dart';
import 'package:flutter/material.dart';

class Routes {
  static Map<String, WidgetBuilder> get routes {
    return {
      RouteList.splash: (context) => SplashScreen(),
      RouteList.preLogin: (context) => PreLoginScreen(),
      RouteList.login: (context) => ChangeNotifierProvider(
          create: (_) => LoginViewModel(), child: LoginScreen()),
      RouteList.dashBoard: (context) => ChangeNotifierProvider(
          create: (context) => DashBoardViewModel(), child: DashBoard()),
      RouteList.addNewsFeed: (context) => AddNewsFeedScreen(),
      RouteList.signup: (context) => SignupScreen(),
      RouteList.roleScreen: (context) => RoleSelectionScreen(),
      RouteList.jobCreate: (context) => ChangeNotifierProvider(
          create: (BuildContext context) => JobCreateViewModel(),
          child: JobCreateView()),
      RouteList.JobSeekFilterScreen: (context) => JobSeekFilterScreen(),
      RouteList.applyJob: (context) => ApplyJobsView(),
      RouteList.account: (context) => AccountScreen(),
      RouteList.JobProfileView: (context) {
        final args = ModalRoute.of(context)!.settings.arguments
                as Map<String, dynamic>? ??
            {};

        final profileData = args['profileData'] as JobProfiles?;
        final isEdit = args['isEdit'] as bool? ?? false;

        return ChangeNotifierProvider(
          create: (_) => JobProfileCreateViewModel(),
          child: JobProfileView(profile: profileData, isEdit: isEdit),
        );
      },
      RouteList.JobListingScreen: (context) => JobListingScreen(),
      RouteList.JobProfileScreen: (context) => JobProfileScreen(),
      RouteList.directorQuickLinks: (context) => DirectorQuickLinks(),
      RouteList.TalentListingScreen: (context) => TalentListingScreen(),
      RouteList.TalentListingFilter: (context) => TalentListingFilter(),
      RouteList.TalentFliterScreen: (context) => TalentsFilterScreen(),
      RouteList.JobListingApplicantsMessege: (context) {
        final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return JobListingApplicantsMessege(
            jobId: args['jobId'],
            applicantId: args['applicantId'],
            userId: args['userId'],
            profilePic: args['profilePic'] ?? "",
            applicant: args['applicant'],
            typeName: args['type'],
            receiverId: args['receiverId'],
            receiverType: args['receiverType'],
            jobEnquiryId: args['jobEnquiryId']);
      },
      RouteList.jobProfileTalentMessage: (context) {
        final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return JobProfileTalentMessage(
            id: args['id'],
            dentalSupplierId: args['dental_supplier_id'],
            dentalPracticeId: args['dental_practice_id'],
            dentalProfessionalId: args['dental_professional_id'],
            talentId: args['talentId'],
            profilePic: args['profile_pic'],
            userId: args['userId'],
            talentEnquiryId: args["talent_enquiry_id"],
            type: args["type"]);
      },
      RouteList.TalentListingMessageScreen: (context) {
        final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return TalentListingMessageScreen(
            jobId: args['jobId'],
            applicantId: args['applicantId'],
            userId: args['userId'],
            userImg: args['userImg'] ?? "",
            profilePic: args['profilePic'] ?? "",
            applicant: args['applicant'],
            typeName: args['type']);
      },
      RouteList.enquiryMessagesView: (context) {
        final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return EnquiryMessagesView(
            jobId: args['jobId'],
            applicantId: args['applicantId'],
            receiverId: args['receiverId'],
            userId: args['userId'],
            profilePic: args['profilePic'] ?? "",
            applicant: args['applicant'],
            typeName: args['type']);
      },
      RouteList.AppliedJobScreen: (context) {
        return AppliedJobScreen();
      },
      RouteList.EnquiriesScreen: (context) {
        return EnquiriesScreen();
      },
      RouteList.JobListingApplicantscreen: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        return JobListingApplicantsScreen(
          jobsListingData: args is Jobs ? args : null,
        );
      },
      RouteList.MyJobProfileScreen: (context) {
        final args = ModalRoute.of(context)!.settings.arguments;
        final jobProfile =
            args is List<JobProfiles> ? args.first : args as JobProfiles;
        return MyJobProfileScreen(jobsListingData: jobProfile);
      },
      RouteList.adddirectorview: (context) => AddDirectorView(),
      RouteList.jobdetailsScreen: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        return JobDetailsScreen(
          job: args as Jobs,
        );
      },
      RouteList.catalogueScreen: (context) => CataloguePage(),
      RouteList.catalogueDetails: (context) => CatalogueDetailsScreen(),
      RouteList.talentdetailsScreen: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        return TalentsDetailsView(talentList: args as JobProfiles);
      },
      RouteList.talentPreview: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        return TalentPreview(talentList: args as JobProfiles);
      },
      RouteList.catalogueFilterScreen: (context) => CatalogueFilterScreen(),
      RouteList.addCatalogScreen: (context) => AddCatalogueScreen(),
      RouteList.myCatalogueFilter: (context) => MyCatalogueFilterWidget(),
      RouteList.myCatalogueScreen: (context) => MyCataloguesScreen(),
      RouteList.directory: (context) => DirectorScreen(),
      RouteList.directoryFilter: (context) => DirectoriesFilterScreen(),
      RouteList.directoryDetailsScreen: (context) => DirectorDetailsScreen(),
      RouteList.learningHubScreen: (context) => LearningHubScreen(),
      RouteList.newCourseScreen: (context) => NewCourseScreen(),
      RouteList.addCourse: (context) => AddCourse(),
      RouteList.courseInfo: (context) => CourseInfo(),
      RouteList.termsAndConditions: (context) => TermsAndConditions(),
      RouteList.contacts: (context) => Contacts(),
      RouteList.myLearningHubScreen: (context) => MyLearningHubScreen(),
      RouteList.myDirectorScreen: (context) => MyDirectorScreen(),
      RouteList.courseDetailScreen: (context) => CourseDetailScreen(),
      RouteList.myAppointment: (context) => AppoinmentScreen(),
      RouteList.professionDirectorScreen: (context) =>
          ProfessionalDirectorScreen(),
      RouteList.professionAddDirectorView: (context) =>
          ProfessionalAddDirectorView(),
      RouteList.bannersListView: (context) => BannersListScreen(),
      RouteList.addBanners: (context) => AddBannersScreen(),
      RouteList.registeredUsersView: (context) {
        final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return RegisteredUsersView(
          courseId: args['course_id'],
          courseStatus: args['course_status'],
          isSameUser: args['is_same_user'],
        );
      },
      RouteList.learningHubMasterView: (context) => LearningHubMasterView(),
      RouteList.learningHubFliterScreen: (context) => LearningHubFilterScreen(),
      RouteList.viewProfileScreen: (context) => ViewProfileView(),
      RouteList.professionalViewProfileScreen: (context) =>
          ProfessionalViewProfileScreen(),
      RouteList.supportScreen: (context) => SupportView(),
      RouteList.supportChatScreen: (context) => SupportMessengerView(),
      RouteList.joinRequestView: (context) => JoinRequestView(),
      RouteList.partnershipRequestView: (context) => PartnershipRequestView(),
      RouteList.membershipRegistrationView: (context) =>
          MembershipRegistrationView(),
      RouteList.partnershipRegistrationView: (context) =>
          PartnershipRegistrationView(),
      RouteList.newsFeedCategoriesView: (context) => NewsFeedCategoriesView(),
      RouteList.createCategoryView: (context) => CreateCategoryView(),
      RouteList.newsFeedScreen: (context) => NewsFeedScreen(),
      RouteList.newsFeedCommunityView: (context) => NewsFeedCommunityView(),
      RouteList.addNewsFeedCommunityView: (context) =>
          AddNewsFeedCommunityView(),
      RouteList.communitMarketView: (context) => CommunityMarketView(),
      RouteList.joinCommunityView: (context) => JoinCommunityView(),
      RouteList.partnershipCommunityRequestView: (context) =>
          PartnershipCommunityRequestView(),
      RouteList.talentEnquiriesView: (context) => TalentEnquiriesView(),
      RouteList.campaignListingView: (context) => CampaignListingView(),
      RouteList.createCampaignView: (context) => CreateCampaignView(),
      RouteList.teamMembersListingView: (context) => TeamMembersListingView(),
      RouteList.createTeamMemberView: (context) => CreateTeamMemberView(),
      RouteList.contactView: (context) => ContactsView(),
      RouteList.createContactView: (context) => CreateContactView(),
      RouteList.contactFilterView: (context) => ContactFilterView(),
      RouteList.coursePreviewScreen: (context) {
        final args = ModalRoute.of(context)?.settings.arguments;
        return CoursePreviewScreen(courseDetails: args as CourseObject);
      },
      RouteList.notificationScreen: (context) => NotificationScreen(),
      RouteList.talentsHireMeScreen: (context) => TalentsHireMeScreen(),
      RouteList.forgotPasswordScreen: (context) => ForgotPasswordScreen(),
      RouteList.termsAndConditionsDetails: (context) =>
          TermsAndConditionsDetails(),
      RouteList.clientScreen: (context) => ClientsScreen(),
      RouteList.interestedScreen: (context) => InterestedScreen(),
      RouteList.suppliesMarketPlace: (context) => SuppliesMarketplaceView(),
      RouteList.suppliesDetailsView: (context) => SuppliesDetailsView(),
      RouteList.suppliesViewOptionsDetailsView: (context) =>
          SuppliesViewOptionsDetailView(),
      RouteList.suppliesCartView: (context) => SuppliesCartView(),
      RouteList.securePaymentView: (context) {
        final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return SecurePaymentView(courseId: args['course_id'] ?? "");
      },
      RouteList.secureOnlinePaymentView: (context) => SecureOnlinePaymentView(),
      RouteList.registrationSuccessView: (context) {
        final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return RegistrationSuccessView(courseId: args['course_id'] ?? "");
      },
      RouteList.courseBookingDetails: (context) {
        final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return CourseBookingDetails(
          courseId: args['course_id'] ?? "",
          courseStatus: args['course_status'],
          isSameUser: args['is_same_user'],
        );
      },
      RouteList.orderRequestReviewView: (context) {
        final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return OrderRequestReviewView(
            selectedProducts: args['selected_products'] ?? {});
      },
      RouteList.reviewPurchaseView: (context) {
        final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return ReviewPurchaseView(
          firstName: args['first_name'],
          lastName: args['last_name'],
          mobile: args['mobile'],
          email: args['email'],
          courseName: args['course_name'],
          courseType: args['course_type'],
          courseId: args['course_id'],
          coursePrice: args['course_price'],
          discount: args['discount'],
        );
      },
      RouteList.notificationFilterView: (context) => NotificationFilterView(),
      RouteList.promotionFilterView: (context) => PromotionFilterView(),
      RouteList.transactionFilterView: (context) => TransactionFilterView(),
      RouteList.addNewsAddressView: (context) => AddNewsAddressView(),
      RouteList.favouritesView: (context) => FavouritesView(),
      RouteList.myOrdersView: (context) => MyOrdersView(),
      RouteList.myOrdersFilterView: (context) => MyOrdersFilterView(),
      RouteList.accountPayRequestsView: (context) => AccountPayRequestsView(),
      RouteList.shippingAddressView: (context) => ShippingAddressView(),
      RouteList.addShippingAddressView: (context) => AddShippingAddressView(),
      RouteList.orderDetailView: (context) => OrderDetailView(),
      RouteList.favouriteFilterView: (context) => FavouriteFilterView(),
      RouteList.ordersView: (context) => OrdersView(),
      RouteList.suppliesModuleView: (context) => SuppliesModuleView(),
      RouteList.suppliesModuleFilterView: (context) => SuppliesModuleFilterView(),
      RouteList.shippingChargesView: (context) => ShippingChargesView(),
      RouteList.suppliesDetailView: (context) => SuppliesDetailView(),
      RouteList.myFavouritesView: (context) => MyFavouritesView(),
      RouteList.promotionsView: (context) => PromotionsView(),
      RouteList.suppliesEnquiriesView: (context) => SuppliesEnquiriesView(), 
      RouteList.suppliesEnquiriesDetailView: (context) => SuppliesEnquiriesDetailView(),
      RouteList.supplierOrderDetailView: (context) => SupplierOrderDetailView(),
      RouteList.orderFilterView: (context) => OrderFilterView(),
      RouteList.ipAccountPayRequestsView: (context) => IpAccountPayRequestsView(),
      RouteList.purchasedOrderItemsView: (context) => PurchasedOrderItemsView(),
      RouteList.purchasedOrderItemsFilterView: (context) => PurchasedOrderItemsFilterView(),
      RouteList.orderSuccessScreen: (context) => OrderSuccessScreen(),
      RouteList.sendEnquiryScreen: (context) {
        final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return SendEnquiryScreen(
          supplyId: args['supply_id'],
          supplyVariantId: args['supply_variant_id'],
         
        );
      },
      RouteList.sendReplyScreen: (context) {
        final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        return SendReplyScreen(
          id: args['id'],
          
         
        );
      },
    };
  }
}
