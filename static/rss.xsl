<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:atom="http://www.w3.org/2005/Atom">
  <xsl:output method="html" version="1.0" encoding="UTF-8" indent="yes"/>
  <xsl:template match="/">
    <html lang="zh">
      <head>
        <meta charset="utf-8"/>
        <meta name="viewport" content="width=device-width, initial-scale=1"/>
        <title><xsl:value-of select="/rss/channel/title"/> RSS</title>
        <style>
          body { max-width: 720px; margin: 2.5rem auto; padding: 0 1rem; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif; line-height: 1.6; color: #222; background: #fff; }
          h1 { font-size: 1.6rem; margin-bottom: .25rem; }
          .subtitle { color: #666; margin-top: 0; }
          .meta { color: #888; font-size: .85rem; }
          .item { border-top: 1px solid #e5e5e5; padding: 1.1rem 0; }
          .item h2 { font-size: 1.1rem; margin: 0 0 .35rem; }
          .item a { color: #0969da; text-decoration: none; }
          .item a:hover { text-decoration: underline; }
          .item .desc { margin: .35rem 0 0; color: #444; }
        </style>
      </head>
      <body>
        <h1><xsl:value-of select="/rss/channel/title"/></h1>
        <p class="subtitle"><xsl:value-of select="/rss/channel/description"/></p>
        <p class="meta">
          <xsl:if test="/rss/channel/link"><a><xsl:attribute name="href"><xsl:value-of select="/rss/channel/link"/></xsl:attribute>网站</a> · </xsl:if>
          <a><xsl:attribute name="href"><xsl:value-of select="/rss/channel/atom:link/@href"/></xsl:attribute>RSS 源</a>
        </p>
        <xsl:for-each select="/rss/channel/item">
          <div class="item">
            <h2>
              <a>
                <xsl:attribute name="href"><xsl:value-of select="link"/></xsl:attribute>
                <xsl:value-of select="title"/>
              </a>
            </h2>
            <p class="meta"><xsl:value-of select="pubDate"/></p>
            <xsl:if test="description">
              <p class="desc"><xsl:value-of select="description"/></p>
            </xsl:if>
          </div>
        </xsl:for-each>
      </body>
    </html>
  </xsl:template>
</xsl:stylesheet>
