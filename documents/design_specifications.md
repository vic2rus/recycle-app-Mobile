# Recycler App - Design Specifications

## Overview
This document outlines the design specifications for the Recycler App mobile application based on Figma designs. The app focuses on waste recycling rewards and includes authentication, dashboard, and transaction management features.

## Brand Colors

### Primary Colors
- **Brand Green**: `#3E8F68` (Main brand color used for backgrounds and primary actions)

### Neutral Colors
- **White**: `#FFFFFF` (Background, cards, text on dark backgrounds)
- **Black**: `#000000` (High contrast text, primary text)
- **White24**: `rgba(255, 255, 255, 0.24)` (Semi-transparent white overlays)
- **Black87**: `rgba(0, 0, 0, 0.87)` (High contrast text with slight transparency)

### Utility Colors
- **Shadow Black 08**: `rgba(0, 0, 0, 0.08)` (Subtle shadows and overlays)

### Fill & Border Colors
- **Fill Light Gray**: `#F7F7F7` (Light background fills)
- **Border Light Gray**: `#F1F1F1` (Borders, subtle dividers)

### Material Grey Shades
- **Grey 600**: `Colors.grey.shade600` (Secondary text, medium contrast)
- **Grey 300**: `Colors.grey.shade300` (Light borders, disabled states)

### Text Colors
- **Grey Text**: `#8B8B8B` (Secondary text content)
- **Input Hint Text**: `#B0B0B0` (Placeholder text in input fields)

### Button Colors
- **Button Gray**: `#D3D3D3` (Disabled button states, secondary buttons)

## Typography

### Font Family
- **Primary Font**: Be Vietnam Pro
- **Weights Available**: Thin, ExtraLight, Light, Regular, Medium, SemiBold, Bold, ExtraBold, Black
- **Styles**: Regular and Italic variants for all weights

### Text Hierarchy
- **H1 (Page Titles)**: Be Vietnam Pro Bold, 24px, Black
- **H2 (Section Headers)**: Be Vietnam Pro SemiBold, 20px, Black  
- **H3 (Card Titles)**: Be Vietnam Pro Medium, 18px, Black
- **Headline Small (Welcome Text)**: Theme.textTheme.headlineSmall with FontWeight.bold
- **Body Text**: Be Vietnam Pro Regular, 16px, Black
- **Body Medium (Descriptions)**: Theme.textTheme.bodyMedium, Grey Text (#8B8B8B)
- **Caption**: Be Vietnam Pro Regular, 14px, Grey 600
- **Small Text**: Be Vietnam Pro Regular, 12px, Grey 600
- **Button Text**: Be Vietnam Pro SemiBold, 16px, varies by button type

## Screen Specifications

### 1. Login Screen (Light Mode)
**Layout**: Centered content with top header and positioned card
- **Background**: Brand Green (#3E8F68) with organic flowing patterns (wireframe.svg)
- **Header**: 
  - Height: 400px
  - Background: Brand Green with SVG pattern overlay
  - Logo: White logo positioned responsively (min 60px or 12% of screen height from top), centered horizontally, responsive height (min 50px or 8% of screen height)
- **Card**: 
  - White rounded container with top-only border radius (24px)
  - Positioned responsively (min 150px or 25% of screen height from top), extends to bottom: 0
  - Padding: 30px top, 24px horizontal
  - Scrollable content with Expanded > SingleChildScrollView > Column structure
- **Title**: "Welcome back" - headlineSmall with FontWeight.bold
- **Subtitle**: "Enter your login details below" - bodyMedium with Grey Text color
- **Spacing**: 8px between title and subtitle, 20px before form fields
- **Input Fields**: 
  - Email input with email_icon.svg prefix
  - Password input with lock_icon.svg prefix and obscureText
  - 12px spacing between fields
  - Uses MyTextField component
- **Forgot Password**: TextButton with primary color and bodyMedium font weight 600
- **Primary Button**: MyButton component, full width, "Continue" text, disabled state initially
- **Social Login**: 
  - Divider with "Or login with" text (Grey 600 color)
  - Row of social buttons: Google, Facebook, Apple (96x56px each)
  - 16px spacing after divider, 24px after social buttons
- **Footer Link**: "Don't have an account? Get Started" with primary color accent, fontWeight 700

### 2. Login Screen (Filled State)
**Same layout as above with:**
- **Email Field**: Pre-filled with "jamesolawale@gmail.com"
- **Password Field**: Filled with masked password (dots)
- **Button State**: Active yellow color indicating ready to proceed

### 3. Dashboard/Home Screen
**Layout**: Full screen with status bar and bottom navigation
- **Header Section**:
  - **Background**: Primary Green with flowing organic patterns
  - **Greeting**: "Hello! Olawale" - White text, H2 style
  - **Points Card**: White rounded card with shadow
    - Points display: "110,500" - Large bold number
    - Icon: Yellow coin/points icon
    - Eye icon for visibility toggle
  - **Stats**: "1,394 Unit Waste Recycled" with recycling icon

- **Action Buttons Row**:
  - **Withdraw**: Icon + label, vertical layout
  - **Redeem**: Icon + label, vertical layout  
  - **Referral**: Icon + label, vertical layout
  - **QR Scan**: Icon + label, vertical layout

- **Achievement Section**:
  - **Card**: Light background with progress indicator
  - **Title**: "Recycling Rookie" with arrow
  - **Progress**: Circular progress indicator

- **Deals Section**:
  - **Title**: "Deals" - H2 style
  - **Cards**: Horizontal scrollable cards with green background and promotional content

- **Recent Transactions**:
  - **Header**: "Recent Transactions" with "See All" link
  - **List Items**: Transaction entries with icons, descriptions, and amounts

- **Bottom Navigation**:
  - **Items**: Home, Redeem, History, Profile
  - **Active State**: Yellow highlight for current tab
  - **Icons**: Outlined style with labels

### 4. Registration Screen
**Layout**: Similar to login with different content
- **Title**: "Welcome!" - H2 style
- **Subtitle**: "Enter your details below to register"
- **Input Fields**:
  - Full Name (person icon)
  - Email (envelope icon)
  - Password (lock icon with show/hide)
- **Terms**: "By proceeding, you agree to the Terms & Conditions"
- **Primary Button**: Yellow "Continue" button
- **Social Options**: Google, Facebook, Apple login
- **Footer**: "Already have an account? Login"

### 5. Registration (Filled State)
**Same layout with:**
- **Name**: "David Olawale"
- **Email**: "jamesolawale@gmail.com"
- **Password**: Filled and masked

### 6. OTP Verification Screens
**Layout**: Centered content with minimal design
- **Title**: "Enter OTP code" - H2 style
- **Subtitle**: "We sent OTP code to jame****@gmail.com"
- **OTP Input**: 
  - Single input field with cursor (first screen)
  - 6-digit display "2 4 4 6 8 6" (second screen)
- **Button**: Gray (inactive) / Yellow (active) based on completion
- **Resend**: Link option for resending code

### 7. Forgot Password Flow

#### 7.1 Forgot Password Screen
**Layout**: Similar to login screen with centered content
- **Background**: Brand Green (#3E8F68) with organic flowing patterns (wireframe.svg)
- **Header**: 
  - Height: 400px
  - Background: Brand Green with SVG pattern overlay
  - Logo: White logo positioned responsively, centered horizontally
- **Card**: 
  - White rounded container with top-only border radius (24px)
  - Positioned responsively, extends to bottom: 0
  - Padding: 30px top, 24px horizontal
  - Scrollable content structure
- **Title**: "Forgot Password?" - headlineSmall with FontWeight.bold
- **Subtitle**: "Enter your email address and we'll send you a link to reset your password" - bodyMedium with Grey Text color
- **Spacing**: 8px between title and subtitle, 20px before form fields
- **Input Field**: 
  - Email input with email_icon.svg prefix
  - Uses MyTextField component with email validation
- **Primary Button**: MyButton component, full width, "Send Reset Link" text
- **Footer Link**: "Remember your password? Back to Login" with primary color accent

#### 7.2 Reset Password Screen
**Layout**: Similar auth screen pattern with form validation
- **Background**: Brand Green (#3E8F68) with organic flowing patterns
- **Header**: 
  - Height: 400px
  - Background: Brand Green with SVG pattern overlay
  - Logo: White logo positioned responsively, centered horizontally
- **Card**: 
  - White rounded container with top-only border radius (24px)
  - Positioned responsively, extends to bottom: 0
  - Padding: 30px top, 24px horizontal
  - Scrollable content structure
- **Title**: "Reset Password" - headlineSmall with FontWeight.bold
- **Subtitle**: "Enter your new password below" - bodyMedium with Grey Text color
- **Spacing**: 8px between title and subtitle, 20px before form fields
- **Input Fields**: 
  - New Password input with lock_icon.svg prefix and obscureText
  - Confirm Password input with lock_icon.svg prefix and obscureText
  - 12px spacing between fields
  - Uses MyTextField component with manual validation
- **Validation Rules**:
  - Password minimum 8 characters
  - Passwords must match
  - Real-time validation with SnackBar error messages
- **Primary Button**: MyButton component, full width, "Reset Password" text
- **Success Flow**: Navigates to login screen after successful password reset

#### 7.3 Forgot Password User Flow
**Complete Flow Navigation**:
1. **Login Screen** → "Forgot Password?" link → **Forgot Password Screen**
2. **Forgot Password Screen** → Enter email → Send reset request → **OTP Verification Screen**
3. **OTP Verification Screen** → Enter OTP → Verify → **Reset Password Screen**
4. **Reset Password Screen** → Enter new passwords → Reset → **Login Screen**

**Integration Points**:
- Login screen includes "Forgot Password?" TextButton with primary color
- OTP verification screen handles forgot password flow context
- Success messages displayed via SnackBar notifications
- Error handling with user-friendly messages throughout flow

### 8. Transaction Screens
**Redeem Points Flow**:
- **Header**: "Redeem Points" with back button
- **Recent Transactions**: List with MTN Airtime entries showing amounts and dates
- **Transaction Details**: Amount, date, status indicators

**Airtime Purchase Flow**:
- **Network Selection**: MTN Nigeria with logo
- **Amount Input**: "₦200.00" with number formatting
- **Phone Number**: Input field with validation
- **Points Display**: Available points shown
- **Continue Button**: Yellow, full width

**Password Confirmation**:
- **Title**: "Enter Password"
- **Subtitle**: "Enter your password to complete transaction"
- **Password Field**: Masked input with show/hide toggle
- **Biometric Option**: Fingerprint icon alternative

**Success Screen**:
- **Background**: Green with success patterns
- **Title**: "Redeem Successful! ✓"
- **Details Card**: White card with transaction summary
  - Redemption Details header
  - MTN Nigeria service
  - Phone number: 08847***93
  - Amount: ₦200.00
  - Points used: 200 pt
  - Date: 25 Jan 2024
- **Action Button**: "Back to Home" - Yellow button

### 8. Referral Screen
**Layout**: Full screen with illustration and content
- **Background**: Green with flowing patterns
- **Illustration**: Gift box icon at top
- **Content Card**: White rounded container
- **Title**: "Get 100 pt for each friend you invite. They also get 100 pt too!"
- **Subtitle**: Explanation text about referral rewards
- **Referral Code**: "A5SH4NT" in highlighted box with copy icon
- **Action Button**: "Invite Friends" - Yellow button
- **Additional Info**: "New Referral Value" and reward details

## Component Specifications

### Buttons
**Primary Button (MyButton Component)**:
- Background: Brand Green (`#3E8F68`) when enabled, Button Gray (`#D3D3D3`) when disabled
- Text: Black for enabled, varies for disabled states
- Height: Determined by component implementation
- Border Radius: Determined by component implementation
- Full width on mobile
- States: Enabled/Disabled with isDisabled property

**Secondary Button**:
- Background: Fill Light Gray (#F7F7F7)
- Text: Black, Be Vietnam Pro SemiBold, 16px
- Same dimensions as primary

**Social Login Buttons (_SocialIconButton Component)**:
- Background: White
- Border: Border Light Gray (#F1F1F1), 1px
- Size: 96px width × 56px height
- Border Radius: 12px
- Content: SVG icon (24×24px) centered
- Icons: google_icon.svg, fb_icon.svg, apple_icon.svg

**Text Buttons**:
- Forgot Password: Primary color, bodyMedium with fontWeight 600
- Footer Links: Primary color, bodyMedium with fontWeight 700
- No background, minimal padding

### Input Fields
**Standard Input (MyTextField Component)**:
- Component: Uses MyTextField with hintText and prefixImage properties
- Email Field: hintText "Enter email", prefixImage "assets/images/auth/email_icon.svg", keyboardType emailAddress
- Password Field: hintText "Enter password", prefixImage "assets/images/auth/lock_icon.svg", obscureText true
- Styling: Determined by MyTextField component implementation
- Spacing: 12px between consecutive fields

**OTP Input**:
- Individual digit display
- Large, bold numbers
- Spacing between digits
- Active state with cursor

### Cards
**Standard Card**:
- Background: White
- Border Radius: 12px
- Shadow: Subtle drop shadow
- Padding: 16px

**Auth Screen Cards** (Login, Registration, etc.):
- **Layout**: Positioned container with fixed top position and flexible bottom
- **Scrollable Content**: Wrapped in SingleChildScrollView with Expanded widget for overflow handling
- **Structure**: 
  - Container with top-only border radius (24px)
  - Padding: 30px top, 24px horizontal
  - Content wrapped in Expanded > SingleChildScrollView > Column
- **Overflow Behavior**: Automatically scrollable when content exceeds available space
- **Keyboard Handling**: Content scrolls to accommodate keyboard appearance
- **Implementation**: Prevents RenderFlex overflow errors on smaller screens

**Points Card**:
- White background
- Rounded corners
- Shadow elevation
- Icon + large number layout
- Eye icon for toggle

**Transaction Card**:
- White background
- Left icon, center content, right amount
- Divider lines between items

### Icons
**Style**: SVG-based icons from assets
**Auth Icons**:
- Email: assets/images/auth/email_icon.svg
- Lock: assets/images/auth/lock_icon.svg
- Google: assets/images/auth/google_icon.svg
- Facebook: assets/images/auth/fb_icon.svg
- Apple: assets/images/auth/apple_icon.svg

**General Icons**:
- Logo: assets/images/general/white_logo.svg (responsive height: min 50px or 8% of screen height)
- Pattern: assets/images/general/wireframe.svg (background overlay)

**Size**: 24px standard for social icons, responsive for logo (min 50px or 8% of screen height)
**Color**: Determined by SVG asset design

### Navigation
**Bottom Navigation**:
- Background: White
- Height: 80px (including safe area)
- 4-5 tabs maximum
- Active state: Yellow color + icon fill
- Inactive: Gray outline icons
- Labels: Small text below icons

## Spacing System
- **Base Unit**: 4px
- **Small**: 8px (2 units) - Used between title and subtitle
- **Medium**: 12px (3 units) - Used between form fields
- **Large**: 16px (4 units) - Used after dividers
- **XLarge**: 20px (5 units) - Used before form sections
- **XXLarge**: 24px (6 units) - Used for major section spacing, horizontal padding
- **XXXLarge**: 30px (7.5 units) - Used for top padding in cards

## Border Radius
- **Small**: 4px (small elements)
- **Medium**: 8px (buttons, inputs)
- **Large**: 12px (social buttons, cards)
- **XLarge**: 16px (major containers)
- **Auth Cards**: 24px (top-only border radius for positioned cards)

## Shadows
**Card Shadow**:
- Offset: 0px 2px
- Blur: 8px
- Color: Shadow Black 08 (rgba(0, 0, 0, 0.08))

**Button Shadow** (when elevated):
- Offset: 0px 4px
- Blur: 12px
- Color: rgba(62, 143, 104, 0.3) (Brand Green with transparency)

## Responsive Behavior
- **Mobile First**: Designs optimized for mobile screens
- **Safe Areas**: Respect iOS/Android safe areas
- **Minimum Touch Targets**: 44px minimum for interactive elements
- **Keyboard Handling**: Inputs scroll into view when keyboard appears
- **Content Overflow**: Auth screens use scrollable containers to prevent layout overflow on smaller screens or when keyboard appears

### Responsive Positioning and Sizing
**Logo Positioning**: Uses `math.max(60.0, MediaQuery.of(context).size.height * 0.12)`
- Small screens (< 500px height): Minimum 60px from top
- Medium screens (500-833px height): ~60-100px from top
- Large screens (> 833px height): 12% of screen height

**Logo Height**: Uses `math.max(50.0, MediaQuery.of(context).size.height * 0.08)`
- Small screens (< 625px height): Minimum 50px height
- Medium screens (625-875px height): ~50-70px height
- Large screens (> 875px height): 8% of screen height

**Card Positioning**: Uses `math.max(150.0, MediaQuery.of(context).size.height * 0.25)`
- Small screens (< 600px height): Minimum 150px from top
- Medium screens (600-1000px height): ~150-250px from top
- Large screens (> 1000px height): 25% of screen height

**Implementation**: All responsive calculations use `dart:math` library with `math.max()` to ensure minimum values while scaling proportionally with screen size.

## Layout Implementation Patterns

### Auth Screen Layout Pattern
**Structure** (Applied to Login, Registration, OTP, etc.):
```dart
Scaffold(
  body: SingleChildScrollView(
    child: SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Stack(
        children: [
          // Header with background pattern
          _Header(),
          // Positioned scrollable content card
          Positioned(
            top: 250,
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24.0),
                  topRight: Radius.circular(24.0),
                ),
                color: Colors.white,
              ),
              child: Padding(
                padding: EdgeInsets.only(top: 30.0, left: 24.0, right: 24.0),
                child: Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      // Form content here
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
)
```

**Benefits**:
- Prevents RenderFlex overflow errors
- Maintains visual design integrity
- Handles keyboard appearance gracefully
- Provides consistent scrolling behavior across auth screens
- Responsive to different screen sizes

## API Integration Specifications

### Authentication APIs
**Base URL**: Configured via environment variables
**Headers**: Standard authentication headers as required

#### Forgot Password Flow APIs
**1. Forgot Password OTP Request**
- **Endpoint**: `POST /forgot-password-otp`
- **Purpose**: Request OTP for password reset
- **Request Body**: 
  ```json
  {
    "email": "user@example.com"
  }
  ```
- **Success Response**: 200 OK with success message
- **Error Handling**: Display user-friendly error messages via SnackBar

**2. Reset Password with OTP**
- **Endpoint**: `POST /reset-password-otp`
- **Purpose**: Verify OTP and reset password in one step
- **Request Body**: 
  ```json
  {
    "email": "user@example.com",
    "otp": "123456",
    "password": "newpassword123"
  }
  ```
- **Success Response**: 200 OK with success message
- **Error Handling**: Display validation errors and API errors via SnackBar
- **Navigation**: Redirect to login screen on success

#### API Service Implementation
**Service Layer**: Uses `AuthRepository` and `AuthService` for API calls
**Error Handling**: Consistent error message display using `ToastService`
**Loading States**: Button loading indicators during API requests
**Validation**: Client-side validation before API calls

### Routing and Navigation

#### Forgot Password Flow Routes
**Route Definitions** (in `app_routes.dart`):
- **Forgot Password**: `/forgot-password` → `ForgotPasswordPage`
- **Reset Password**: `/reset-password` → `ResetPasswordPage`

**Navigation Methods**:
- `AppRoutes.navigateToForgotPassword(context)` - Navigate from login to forgot password
- `AppRoutes.navigateToResetPassword(context, {required email, required otp})` - Navigate from OTP verification to reset password

**Route Parameters**:
- Reset Password route accepts `email` and `otp` as required named arguments
- Parameters passed through route arguments for secure data transfer

**Integration Points**:
- Login screen: "Forgot Password?" TextButton calls `navigateToForgotPassword`
- OTP verification: Success flow calls `navigateToResetPassword` with email and OTP
- Reset password: Success flow navigates back to login screen using `Navigator.pushReplacementNamed`

## Accessibility
- **Color Contrast**: Minimum 4.5:1 ratio for text
- **Touch Targets**: Minimum 44px for interactive elements
- **Focus States**: Clear focus indicators for keyboard navigation
- **Screen Reader**: Proper labels and descriptions for all interactive elements

## Animation Guidelines
- **Duration**: 200-300ms for micro-interactions
- **Easing**: Ease-out for entrances, ease-in for exits
- **Loading States**: Skeleton screens or spinners
- **Transitions**: Smooth page transitions with slide animations

## States
**Button States**:
- Default: Standard appearance
- Hover: Slight color darkening (web)
- Active/Pressed: Darker shade + slight scale
- Disabled: 50% opacity, no interaction
- Loading: Spinner overlay

**Input States**:
- Default: Light gray background
- Focus: Yellow border
- Error: Red border + error message
- Success: Green border (when applicable)
- Disabled: Reduced opacity

**Card States**:
- Default: Standard shadow
- Hover: Increased shadow (web)
- Active: Slight scale + shadow increase
- Loading: Skeleton content or spinner overlay