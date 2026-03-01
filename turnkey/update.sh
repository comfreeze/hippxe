#!/usr/bin/env bash
set -u
#
# Script to refresh Turnkey images
# - This script downloads specified Turnkey ISO images.
#
## Project
TITLE="Turnkey";
SUBTITLE="turnkey";
## Mirror Definition
ROOT_PATH="/turnkeylinux/images/iso";
## Architecture targets
AVAILABLE_ARCHES=(amd64 i386);
TARGET_ARCHES=(amd64);
## Available Versions
KNOWN_VERSIONS=(13.0-wheezy 13.0.1-wheezy 14.1-jessie);
TARGET_VERSIONS=(14.1-jessie);
## Extended Options
EXTENDED_OPTIONS=(ansible asp-net-apache b2evolution bitkey bugzilla cakephp canvas codeigniter collabtive concrete5 core couchdb django dokuwiki domain-controller drupal7 d107 elgg espocrm etherpad ezpublish fileserver foodsoft gallery ghost gitlab gnusocial icescrum jenkins joomla3 lamp laravel lighttpd limesurvey lxc magento mahara mambo mantis mattermost mediaserver mediawiki mibew moinmoin mongodb moodle mysql nginx-php-fastcgi nodejs observium odoo omeka openldap openvpn orangehrm oscommerce otrs owncloud phpbb phplist phreebooks piwik pligg plone postgresql prestashop processmaker projectpier punbb rails redmine revision-control roundup sahana-eden silverstripe simpleinvoices simplemachines sitracker sugarcrm suitecrm symfony tkldev tomatocart tomcat tomcat-apache torrentserver trac tracks twiki typo3 ushahidi vanilla vtiger web2py wordpress xoops yiiframework zencart zurmo);
## Option Selection
TARGET_OPTIONS=(ansible core couchdb django dokuwiki gitlab icescrum jenkins mattermost mediawiki mysql nginx-php-fastcgi nodejs openldap openvpn postgresql redmine trac wordpress);

function build_url() {
    URL="${PROTOCOL}://${BASE_HOST}${ROOT_PATH}"
}

function build_filetarget() {
    FILETARGET="turnkey-${OPTION}-${VERSION}-${ARCH}.iso"
}

run_distro_update
