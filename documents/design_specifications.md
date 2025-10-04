# Recycler App - Design Specifications

## Overview
This document outlines the design specifications for the Recycler App mobile application based on Figma designs. The app focuses on waste recycling rewards and includes authentication, dashboard, and transaction management features.

## Brand Colors

### Primary Colors
- **Primary Green**: `#3E8F68` (Main brand color used for backgrounds and primary actions)
- **Secondary Green**: `#66BB6A` (Lighter variant for secondary elements)
- **Dark Green**: `#2E6B4F` (Used for darker elements and text on light backgrounds)

### Accent Colors
- **Primary Yellow**: `#FDBE44` (Used for CTAs, highlights, and active states)
- **Warning Orange**: `#FF9800` (For important actions and notifications)

### Neutral Colors
- **White**: `#FFFFFF` (Background, cards, text on dark backgrounds)
- **Light Gray**: `#FAFAFA` (Card backgrounds, input fields)
- **Medium Gray**: `#D3D3D3` (Secondary text, placeholders, dividers)
- **Border Gray**: `#F1F1F1` (Borders, subtle dividers)
- **Dark Gray**: `#424242` (Primary text, icons)
- **Black**: `#000000` (High contrast text)

## Typography

### Font Family
- **Primary Font**: Be Vietnam Pro
- **Weights Available**: Thin, ExtraLight, Light, Regular, Medium, SemiBold, Bold, ExtraBold, Black
- **Styles**: Regular and Italic variants for all weights

### Text Hierarchy
- **H1 (Page Titles)**: Be Vietnam Pro Bold, 24px, Dark Gray
- **H2 (Section Headers)**: Be Vietnam Pro SemiBold, 20px, Dark Gray
- **H3 (Card Titles)**: Be Vietnam Pro Medium, 18px, Dark Gray
- **Body Text**: Be Vietnam Pro Regular, 16px, Dark Gray
- **Caption**: Be Vietnam Pro Regular, 14px, Medium Gray
- **Small Text**: Be Vietnam Pro Regular, 12px, Medium Gray
- **Button Text**: Be Vietnam Pro SemiBold, 16px

## Screen Specifications

### 1. Login Screen (Light Mode)
**Layout**: Centered content with top illustration
- **Background**: Primary Green gradient with organic flowing patterns
- **Illustration**: White recycling bin icon with yellow recycling symbol
- **Card**: White rounded container with 16px padding
- **Title**: "Welcome back" - H2 style
- **Subtitle**: "Enter your login details below" - Caption style
- **Input Fields**: 
  - Email input with envelope icon
  - Password input with lock icon and show/hide toggle
  - Border radius: 8px
  - Padding: 12px 16px
  - Background: Light Gray (#FAFAFA)
  - Border: Border Gray (#F1F1F1) default, Primary Yellow (#FDBE44) on focus
- **Primary Button**: Yellow background (#FDBE44), white text, full width, 48px height
- **Secondary Actions**: Social login buttons (Google, Facebook, Apple)
- **Footer Link**: "Don't have an account? Get Started" with green accent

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

### 7. Transaction Screens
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
**Primary Button**:
- Background: Yellow (`#FDBE44`)
- Text: White, Be Vietnam Pro SemiBold, 16px
- Height: 48px
- Border Radius: 8px
- Full width on mobile
- Hover/Active: Darker yellow shade

**Secondary Button**:
- Background: Light Gray (#FAFAFA)
- Text: Dark Gray, Be Vietnam Pro SemiBold, 16px
- Same dimensions as primary

**Social Login Buttons**:
- Background: White
- Border: Light gray, 1px
- Icon + text layout
- Height: 48px
- Border Radius: 8px

### Input Fields
**Standard Input**:
- Background: Light Gray (`#FAFAFA`)
- Border: Border Gray (`#F1F1F1`) default, Yellow (`#FDBE44`) focus, Red (error)
- Border Radius: 8px
- Padding: 12px 16px
- Height: 48px
- Placeholder: Medium Gray text
- Icon: Left-aligned, Medium Gray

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
**Style**: Outlined/Linear style
**Size**: 24px standard, 20px for small contexts
**Color**: Medium Gray (default), Yellow (active), White (on dark backgrounds)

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
- **Small**: 8px (2 units)
- **Medium**: 16px (4 units)
- **Large**: 24px (6 units)
- **XLarge**: 32px (8 units)

## Border Radius
- **Small**: 4px (small elements)
- **Medium**: 8px (buttons, inputs)
- **Large**: 12px (cards)
- **XLarge**: 16px (major containers)

## Shadows
**Card Shadow**:
- Offset: 0px 2px
- Blur: 8px
- Color: rgba(0, 0, 0, 0.1)

**Button Shadow** (when elevated):
- Offset: 0px 4px
- Blur: 12px
- Color: rgba(253, 190, 68, 0.3)

## Responsive Behavior
- **Mobile First**: Designs optimized for mobile screens
- **Safe Areas**: Respect iOS/Android safe areas
- **Minimum Touch Targets**: 44px minimum for interactive elements
- **Keyboard Handling**: Inputs scroll into view when keyboard appears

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