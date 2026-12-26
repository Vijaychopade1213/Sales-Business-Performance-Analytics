# Sales and Business Performance Analytics

## Résumé entry

**Independent portfolio project | Synthetic retail data | Python, pandas, MySQL, Power BI, DAX, Excel**

- Cleaned 100,000 retail records into 99,151 valid orders and reconciled 17 KPIs against saved Python and MySQL reports, preserving 398 unknown discounts.
- Built a five-page Power BI report with 29 DAX measures, category drill-through and time comparisons. Checked 10 monthly metrics against Python over 36 months.
- Automated an Excel dashboard with five linked PivotTables, five slicers and four charts. Checked 51 grouped results and five grand totals against the source CSV.
- Analysed 5,000 customers using RFM and monthly cohorts. Identified 1,037 customers for a potential reactivation test and measured 35.40% next-month activity.

## Interview introduction

I built a sales analytics project using three years of synthetic retail data. My main question was whether high discounts were profitable across categories. I followed transactions from cleaning through SQL and Python analysis to Power BI and Excel. At a 30% discount the group lost about ₹44,478, but four of five categories still made a gross profit. I would start with a review of Home & Kitchen product costs and test changes before recommending a wider discount policy.

## Interview practice

### 1. Missing discounts zero का केले नाहीत?

Zero म्हणजे discount दिला नाही हे माहीत आहे. Missing म्हणजे तो किती होता हे माहीत नाही. 398 orders activity मध्ये ठेवल्या. Revenue, profit आणि AOV साठी 98,753 known orders वापरल्या.

### 2. Weighted margin कसा काढला?

एकूण known gross profit ला एकूण known revenue ने भागून 100 ने गुणले. निकाल 21.69% आला. प्रत्येक order च्या margin ची साधी सरासरी घेतली असती तर लहान आणि मोठ्या order ला सारखेच वजन मिळाले असते.

### 3. Repeat rate 100% असून month-one retention 35.40% कसे?

पूर्ण तीन वर्षांत सर्व customers नी पुन्हा खरेदी केली. पहिल्या observed खरेदीनंतर लगेच पुढच्या calendar month मध्ये 5,000 पैकी फक्त 1,770 customers नी खरेदी केली. दोन metrics वेगवेगळे कालावधी मोजतात.

### 4. RFM score मध्ये ties कसे हाताळले?

Recency, frequency आणि monetary value साठी पाच गट केले. समान values आल्यास customer ID वापरून क्रम निश्चित केला. त्यामुळे समान values जवळच्या दोन score bands मध्ये विभागल्या जाऊ शकतात. At-risk म्हणजे churn झाल्याचा पुरावा नाही.

### 5. Loss-making orders आणि loss-making customers यात काय फरक आहे?

5,402 orders वर तोटा झाला. प्रत्येक customer च्या सर्व known orders चा profit एकत्र केल्यावर फक्त पाच customers चा एकूण gross profit negative होता.

### 6. Model आणि dashboard कसे तपासले?

Date, customer आणि product dimensions मधून FactSales filter होते. आधी unfiltered KPIs तपासले. नंतर year, region आणि channel यांच्या 30 combinations साठी orders, revenue आणि profit CSV सोबत जुळवले.

### 7. Business impact काय सांगाल?

हा synthetic portfolio project आहे. मी discount risk ओळखला आणि controlled test सुचवली. प्रत्यक्ष revenue वाढ, खर्च बचत किंवा campaign uplift मोजलेला नाही.

## Evidence for follow-up questions

- [Customer activity](../reports/customer_behaviour/06_retention/customer_retention_by_age.csv)
- [DAX monthly validation](../powerbi/Final/monthly_validation.csv)
- [Excel validation](../excel/final_validation.csv)
- [Discount performance](../reports/discount_profitability/02_levels/discount_level_summary.csv)
