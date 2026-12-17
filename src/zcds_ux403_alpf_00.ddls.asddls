@AbapCatalog.sqlViewName: 'ZCDSUX403ALPF00'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'UX403 ALP Filter Area'
@Analytics.query: true
@Metadata.allowExtensions: true
@OData.publish: true

define view ZCDS_UX403_ALPF_00
  as select from SEPM_P_SalesOrderItemCube( P_DisplayCurrency: 'USD' )
{
      @EndUserText.label: 'Sales Order'
  key SalesOrder,
      @EndUserText.label: 'Sales Order Item'
  key SalesOrderItem,
      @EndUserText.label: 'Product'
      Product,
      @EndUserText.label: 'Product Category'
      ProductCategory,
      @EndUserText.label: 'Product Type'
      ProductType,
      @EndUserText.label: 'Customer'
      @AnalyticsDetails.query.display: #TEXT_KEY
      Customer,
      @EndUserText.label: 'Gross Amount'
      GrossAmountInDisplayCurrency as GrossAmount,
      DisplayCurrency              as Currency
}
