<?xml version="1.0" encoding="windows-1251"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
<xsl:decimal-format NaN = "" decimal-separator = "." />
<xsl:output method="xml" encoding="windows-1251" />
<xsl:template match="/">
<root>
	<xsl:element name="info">
                <xsl:attribute name="account"><xsl:value-of select="//root/info/@account"/></xsl:attribute>
                <xsl:attribute name="id_discount">91</xsl:attribute>
                <xsl:attribute name="id_bonus">0</xsl:attribute>
                <xsl:attribute name="people"><xsl:value-of select="//root/info/@person"/></xsl:attribute>
                <xsl:attribute name="summa"><xsl:value-of select="//root/info/@total"/></xsl:attribute>
                <xsl:attribute name="is_deleted">0</xsl:attribute>
                <xsl:attribute name="is_ejected">0</xsl:attribute>
                <xsl:attribute name="is_expire">0</xsl:attribute>
                <xsl:attribute name="is_exist">0</xsl:attribute>
                <xsl:attribute name="is_manager">0</xsl:attribute>
                <xsl:attribute name="is_locked">0</xsl:attribute>
                <xsl:attribute name="reason_lock"><xsl:text> </xsl:text></xsl:attribute>
                <xsl:attribute name="disclimit">0</xsl:attribute>
                <xsl:attribute name="unpay">0</xsl:attribute>
                <xsl:attribute name="dopinfo"><xsl:text> </xsl:text></xsl:attribute>
      </xsl:element>
</root>
</xsl:template>
</xsl:stylesheet>
