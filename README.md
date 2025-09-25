# Renewable Energy Project Development

Smart contract system that enables comprehensive management of renewable energy projects from initial site assessment through construction completion.

## What This Does

Handles the complete project development lifecycle including site registration with capacity and energy type tracking, permit coordination with issuing authorities, financing arrangements with approval workflows, and construction project management with timeline monitoring.

## Core Features

* Automated site viability scoring (70+ threshold for viable status)
* Permit lifecycle management with expiry tracking using block-height calculations
* Financing approval workflow with detailed terms tracking
* Construction timeline monitoring with planned vs actual completion dates

The contract uses optional types for completion dates and implements proper access control where developers can register sites and arrange financing independently, while only authorized users can conduct assessments, issue permits, and approve financing. Built with scalability considerations using separate maps for each workflow stage.
